-- v205: The acting person comes from the sign-in, not from what the phone sends.
-- Idempotent: safe to run several times. No data is deleted.
--
--  1. profiles.auth_uid: binds an older profile row (random id) to a sign-in.
--  2. caller_is_service(): one place that tells the server key apart.
--  3. Chat: own messages by sign-in, moderators keep their rights.
--  4. Notifications helper only for the database itself.
--  5. XP: add_user_xp knows the server key again, skill XP adds up in one
--     step, module XP is paid only once.
--  6. Votes and achievements only for the own sign-in.
--  7. Private profile fields (real name, birth data) only for the owner.
--  8. Daily limits and streaks by the day in Germany.

-- ── 1. profiles.auth_uid ──────────────────────────────────────────────────
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS auth_uid uuid;
CREATE UNIQUE INDEX IF NOT EXISTS profiles_auth_uid_key
  ON public.profiles (auth_uid) WHERE auth_uid IS NOT NULL;

-- Only the server sets the binding.
CREATE OR REPLACE FUNCTION public.keep_profile_auth_uid() RETURNS trigger
LANGUAGE plpgsql SET search_path = '' AS $$
BEGIN
  IF current_user NOT IN ('anon', 'authenticated') THEN
    RETURN NEW;
  END IF;
  IF TG_OP = 'INSERT' THEN
    NEW.auth_uid := NULL;
  ELSE
    NEW.auth_uid := OLD.auth_uid;
  END IF;
  RETURN NEW;
END $$;

DROP TRIGGER IF EXISTS zz_keep_auth_uid ON public.profiles;
CREATE TRIGGER zz_keep_auth_uid
  BEFORE INSERT OR UPDATE ON public.profiles
  FOR EACH ROW EXECUTE FUNCTION public.keep_profile_auth_uid();

-- ── 2. Server key detection ───────────────────────────────────────────────
-- PostgREST 12 only sets request.jwt.claims (JSON); older versions set
-- request.jwt.claim.role. Both are read.
CREATE OR REPLACE FUNCTION public.caller_is_service() RETURNS boolean
LANGUAGE plpgsql STABLE SET search_path = '' AS $$
DECLARE
  claims text := NULLIF(current_setting('request.jwt.claims', true), '');
  r text;
BEGIN
  IF claims IS NOT NULL THEN
    BEGIN
      r := claims::jsonb ->> 'role';
    EXCEPTION WHEN others THEN
      r := NULL;
    END;
  END IF;
  r := COALESCE(r, NULLIF(current_setting('request.jwt.claim.role', true), ''));
  RETURN COALESCE(r = 'service_role', false);
END $$;

-- Moderators of the chat (by profile id or bound sign-in).
CREATE OR REPLACE FUNCTION public.chat_moderator() RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT auth.uid() IS NOT NULL AND EXISTS (
    SELECT 1 FROM public.profiles p
    WHERE (p.id = auth.uid() OR p.auth_uid = auth.uid())
      AND lower(replace(COALESCE(p.role, ''), '-', '_'))
        IN ('admin', 'moderator', 'mod', 'root', 'root_admin'))
$$;
REVOKE ALL ON FUNCTION public.chat_moderator() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.chat_moderator() TO authenticated, service_role;

-- ── 3. Chat messages ──────────────────────────────────────────────────────
DO $$
DECLARE r record;
BEGIN
  IF to_regclass('public.chat_messages') IS NULL THEN RETURN; END IF;
  -- Every older edit/delete rule goes (some matched by name only).
  FOR r IN SELECT policyname FROM pg_policies
           WHERE schemaname = 'public' AND tablename = 'chat_messages'
             AND cmd IN ('UPDATE', 'DELETE') LOOP
    EXECUTE format('DROP POLICY %I ON public.chat_messages', r.policyname);
  END LOOP;
  CREATE POLICY chat_messages_update_own ON public.chat_messages
    FOR UPDATE TO authenticated
    USING (user_id::text = auth.uid()::text)
    WITH CHECK (user_id::text = auth.uid()::text);
  CREATE POLICY chat_messages_delete_own ON public.chat_messages
    FOR DELETE TO authenticated
    USING (user_id::text = auth.uid()::text);
  CREATE POLICY chat_messages_admin_update ON public.chat_messages
    FOR UPDATE TO authenticated
    USING (public.chat_moderator()) WITH CHECK (public.chat_moderator());
  CREATE POLICY chat_messages_admin_delete ON public.chat_messages
    FOR DELETE TO authenticated
    USING (public.chat_moderator());
  REVOKE UPDATE, DELETE ON public.chat_messages FROM anon;

  -- Direct writes from the app: only as oneself (the server key is free).
  FOR r IN SELECT policyname FROM pg_policies
           WHERE schemaname = 'public' AND tablename = 'chat_messages'
             AND cmd = 'INSERT' LOOP
    EXECUTE format('DROP POLICY %I ON public.chat_messages', r.policyname);
  END LOOP;
  CREATE POLICY chat_messages_insert_own ON public.chat_messages
    FOR INSERT TO authenticated
    WITH CHECK (user_id::text = auth.uid()::text);
  REVOKE INSERT ON public.chat_messages FROM anon;
END $$;

-- Names only the team may carry (same rules and folding table as
-- workers/src/lib/names.js): NFKC, lower case, NFKC, then look-alike and
-- accented letters folded to a-z.
CREATE OR REPLACE FUNCTION public.name_fold(p_name text) RETURNS text
LANGUAGE sql IMMUTABLE SET search_path = '' AS $fn$
  SELECT translate(normalize(lower(normalize(COALESCE(p_name, ''), NFKC)), NFKC),
    'àáâãäåçèéêëìíîïñòóôõöùúûüýÿāăąćĉċčďēĕėęěĝğġģĥĩīĭįĵķĺļľńņňōŏőŕŗřśŝşšţťũūŭůűųŵŷźżžſơưǎǐǒǔǖǘǚǜǟǡǧǩǫǭǰǵǹǻȁȃȅȇȉȋȍȏȑȓȕȗșțȟȧȩȫȭȯȱȳßøæœđłıħŧðþŋĸƀɨаеорсухіјѕкмнтвԁӏёїгпьԛԝαοεικνρτυχβμηάέίόύήω0134578@$|!l',
    'aaaaaaceeeeiiiinooooouuuuyyaaaccccdeeeeegggghiiiijkiiinnnooorrrssssttuuuuuuwyzzzsouaiouuuuuaagkoojgnaaaeeiioorruusthaeooooysoaodiihtdpnkbiaeopcyxijskmhtbdieirnbqwaoeikvptuxbmnaeiounwoieastbasiii')
$fn$;

-- Folded a-z form without separators (space . _ -) or unfoldable signs.
CREATE OR REPLACE FUNCTION public.name_skeleton(p_name text) RETURNS text
LANGUAGE sql IMMUTABLE SET search_path = '' AS $fn$
  SELECT regexp_replace(public.name_fold(p_name), '[^a-z]', '', 'g')
$fn$;

-- True when every character could be folded (fit as a new name).
CREATE OR REPLACE FUNCTION public.name_clean(p_name text) RETURNS boolean
LANGUAGE sql IMMUTABLE SET search_path = '' AS $fn$
  SELECT public.name_fold(p_name) ~ '^[a-z ._-]*$'
$fn$;

CREATE OR REPLACE FUNCTION public.reserved_name(p_name text) RETURNS boolean
LANGUAGE sql IMMUTABLE SET search_path = '' AS $fn$
  WITH s AS (SELECT public.name_skeleton(p_name) AS v)
  SELECT COALESCE(v <> '' AND (
    v = public.name_skeleton('bot')
    OR strpos(v, public.name_skeleton('toolbot')) > 0
    OR strpos(v, public.name_skeleton('weltenbibliothek')) > 0
    OR EXISTS (SELECT 1 FROM unnest(ARRAY['admin', 'moderator', 'system']) w
               WHERE v LIKE public.name_skeleton(w) || '%' OR v LIKE '%' || public.name_skeleton(w))
  ), false) FROM s
$fn$;

-- A message written directly by the app shows the own profile name, and
-- never the name of someone else's profile.
-- Runs with the rights of the writer (it reads only public profile columns),
-- so current_user tells the app apart from the server.
CREATE OR REPLACE FUNCTION public.chat_sender_name() RETURNS trigger
LANGUAGE plpgsql SET search_path = '' AS $$
DECLARE me jsonb; own text; staff boolean := false;
BEGIN
  IF current_user NOT IN ('anon', 'authenticated') THEN
    RETURN NEW;
  END IF;
  -- An edit never changes who wrote the message.
  IF TG_OP = 'UPDATE' THEN
    NEW := jsonb_populate_record(NEW, COALESCE((
      SELECT jsonb_object_agg(e.key, e.value) FROM jsonb_each(to_jsonb(OLD)) e
      WHERE e.key = ANY (ARRAY['id', 'user_id', 'username', 'avatar_url', 'avatar_emoji',
        'room_id', 'created_at', 'legacy_user_id', 'world', 'realm'])), '{}'::jsonb));
    RETURN NEW;
  END IF;
  -- The own row is read through my_profile() (definer), so the private
  -- columns stay closed to the writer. Team roles come from that row.
  IF current_user = 'authenticated' THEN
    me := public.my_profile();
    own := me ->> 'username';
    staff := lower(replace(COALESCE(me ->> 'role', ''), '-', '_')) IN ('admin', 'root_admin');
  END IF;
  IF own IS NOT NULL AND own !~ '^user_([0-9]+|[0-9a-f]{32})'
     AND (staff OR NOT public.reserved_name(own)) THEN
    NEW.username := own;
  ELSIF public.reserved_name(NEW.username)
     OR NOT public.name_clean(NEW.username)
     OR length(COALESCE(NEW.username, '')) > 40
     OR (own IS NOT NULL AND own !~ '^user_([0-9]+|[0-9a-f]{32})')
     OR EXISTS (SELECT 1 FROM public.profiles p
                WHERE lower(p.username) = lower(COALESCE(NEW.username, ''))) THEN
    NEW.username := 'Mitglied';
  END IF;
  RETURN NEW;
END $$;

DO $$
BEGIN
  IF to_regclass('public.chat_messages') IS NULL THEN RETURN; END IF;
  DROP TRIGGER IF EXISTS zz_chat_sender_name ON public.chat_messages;
  CREATE TRIGGER zz_chat_sender_name
    BEFORE INSERT OR UPDATE ON public.chat_messages
    FOR EACH ROW EXECUTE FUNCTION public.chat_sender_name();
END $$;

-- The old helpers took the user id as a parameter; now the sign-in counts.
CREATE OR REPLACE FUNCTION public.edit_chat_message(
  p_message_id uuid, p_new_content text, p_user_id uuid
) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, pg_temp AS $$
BEGIN
  IF auth.uid() IS NULL THEN RETURN; END IF;
  UPDATE chat_messages
     SET content = left(p_new_content, 4000),
         message = left(p_new_content, 4000),
         edited = TRUE, is_edited = TRUE, edited_at = now()
   WHERE id = p_message_id
     AND user_id::text = auth.uid()::text
     AND is_deleted = FALSE;
END $$;

CREATE OR REPLACE FUNCTION public.delete_chat_message(
  p_message_id uuid, p_user_id uuid
) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, pg_temp AS $$
BEGIN
  IF auth.uid() IS NULL THEN RETURN; END IF;
  UPDATE chat_messages
     SET is_deleted = TRUE, deleted_at = now()
   WHERE id = p_message_id
     AND (user_id::text = auth.uid()::text OR public.chat_moderator());
END $$;

REVOKE ALL ON FUNCTION public.edit_chat_message(uuid, text, uuid),
  public.delete_chat_message(uuid, uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.edit_chat_message(uuid, text, uuid),
  public.delete_chat_message(uuid, uuid) TO authenticated, service_role;

-- ── 4. Notification helper: only for the database's own triggers ─────────
DO $$
BEGIN
  IF to_regprocedure('public.fn_insert_notification_both(uuid,text,text,text,jsonb)') IS NOT NULL THEN
    REVOKE ALL ON FUNCTION public.fn_insert_notification_both(uuid, text, text, text, jsonb)
      FROM PUBLIC, anon, authenticated;
    GRANT EXECUTE ON FUNCTION public.fn_insert_notification_both(uuid, text, text, text, jsonb)
      TO service_role;
  END IF;
END $$;

-- ── 5. XP ─────────────────────────────────────────────────────────────────
CREATE OR REPLACE FUNCTION public.add_user_xp(
  p_user_id text,
  p_amount integer,
  p_reason text DEFAULT NULL
) RETURNS integer
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  new_xp integer;
  uid uuid;
  is_service boolean := public.caller_is_service();
BEGIN
  IF NOT is_service THEN
    IF auth.uid() IS NULL THEN
      RAISE EXCEPTION 'add_user_xp: anonymous calls not allowed';
    END IF;
    BEGIN
      uid := p_user_id::uuid;
    EXCEPTION WHEN invalid_text_representation THEN
      RETURN -1;
    END;
    IF uid <> auth.uid() THEN
      RAISE EXCEPTION 'add_user_xp: caller can only modify own xp';
    END IF;
    IF p_amount > 100 OR p_amount < 0 THEN
      RAISE EXCEPTION 'add_user_xp: self-call amount must be in [0, 100]';
    END IF;
  ELSE
    IF p_amount > 100000 OR p_amount < -100000 THEN
      RAISE EXCEPTION 'add_user_xp: service amount must be in [-100000, 100000]';
    END IF;
    BEGIN
      uid := p_user_id::uuid;
    EXCEPTION WHEN invalid_text_representation THEN
      RETURN -1;
    END;
  END IF;

  UPDATE public.profiles
     SET xp = GREATEST(0, COALESCE(xp, 0) + p_amount)
   WHERE id = uid
   RETURNING xp INTO new_xp;

  IF new_xp IS NULL THEN
    RETURN -1;
  END IF;

  BEGIN
    INSERT INTO public.admin_audit_log
      (admin_username, action, target_identity, details)
    VALUES
      (CASE WHEN is_service THEN 'service_role' ELSE 'self' END, 'xp_grant', p_user_id,
       jsonb_build_object('amount', p_amount, 'reason', p_reason, 'new_xp', new_xp));
  EXCEPTION WHEN undefined_table OR undefined_column THEN
    NULL;
  END;

  RETURN new_xp;
END;
$$;
REVOKE ALL ON FUNCTION public.add_user_xp(text, integer, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.add_user_xp(text, integer, text) TO authenticated, service_role;

-- An older overload, if it is still there, stays for the server only.
DO $$
BEGIN
  IF to_regprocedure('public.add_user_xp(uuid,text,integer)') IS NOT NULL THEN
    REVOKE ALL ON FUNCTION public.add_user_xp(uuid, text, integer) FROM PUBLIC, anon, authenticated;
  END IF;
END $$;

-- Skill XP: added in one statement, at most 100 per call, server only.
DO $$
BEGIN
  IF to_regclass('public.user_skill_tree') IS NULL THEN RETURN; END IF;
  EXECUTE $f$
    CREATE OR REPLACE FUNCTION public.add_skill_xp(
      p_user_id uuid, p_world text, p_skill_key text, p_amount integer
    ) RETURNS jsonb
    LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $b$
    DECLARE
      amt integer := LEAST(GREATEST(COALESCE(p_amount, 0), 0), 100);
      skill text := left(COALESCE(NULLIF(trim(p_skill_key), ''), 'general_activity'), 60);
      row_now public.user_skill_tree;
    BEGIN
      IF NOT public.caller_is_service() THEN
        RAISE EXCEPTION 'add_skill_xp: server only';
      END IF;
      IF p_user_id IS NULL OR amt = 0 THEN RETURN NULL; END IF;
      INSERT INTO public.user_skill_tree AS s (user_id, world, skill_key, xp, level)
      VALUES (p_user_id, p_world, skill, amt, GREATEST(1, LEAST(10, floor(sqrt(amt / 100.0))::integer)))
      ON CONFLICT (user_id, world, skill_key) DO UPDATE
        SET xp = s.xp + EXCLUDED.xp,
            level = GREATEST(1, LEAST(10, floor(sqrt((s.xp + EXCLUDED.xp) / 100.0))::integer))
      RETURNING * INTO row_now;
      RETURN to_jsonb(row_now);
    END $b$
  $f$;
  REVOKE ALL ON FUNCTION public.add_skill_xp(uuid, text, text, integer) FROM PUBLIC, anon, authenticated;
  GRANT EXECUTE ON FUNCTION public.add_skill_xp(uuid, text, text, integer) TO service_role;
END $$;

-- Module XP is paid once per person and module, also when two requests
-- arrive at the same time.
CREATE TABLE IF NOT EXISTS public.module_xp_awards (
  user_id text NOT NULL,
  kind text NOT NULL,
  module_code text NOT NULL,
  xp integer NOT NULL DEFAULT 0,
  awarded_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (user_id, kind, module_code)
);
ALTER TABLE public.module_xp_awards ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.module_xp_awards FROM anon, authenticated;

-- Modules finished before this version already paid out.
DO $$
BEGIN
  IF to_regclass('public.user_vorhang_progress') IS NOT NULL THEN
    INSERT INTO public.module_xp_awards (user_id, kind, module_code)
    SELECT DISTINCT user_id::text, 'vorhang', module_code FROM public.user_vorhang_progress
    WHERE completed_at IS NOT NULL AND module_code IS NOT NULL
    ON CONFLICT DO NOTHING;
  END IF;
  IF to_regclass('public.user_ursprung_progress') IS NOT NULL THEN
    INSERT INTO public.module_xp_awards (user_id, kind, module_code)
    SELECT DISTINCT user_id::text, 'ursprung', module_code FROM public.user_ursprung_progress
    WHERE completed_at IS NOT NULL AND module_code IS NOT NULL
    ON CONFLICT DO NOTHING;
  END IF;
END $$;

CREATE OR REPLACE FUNCTION public.award_module_xp_once(
  p_user_id uuid, p_profile_id uuid, p_kind text, p_module_code text, p_amount integer
) RETURNS integer
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  amt integer := LEAST(GREATEST(COALESCE(p_amount, 0), 0), 1000);
BEGIN
  IF NOT public.caller_is_service() THEN
    RAISE EXCEPTION 'award_module_xp_once: server only';
  END IF;
  IF p_user_id IS NULL OR p_kind NOT IN ('vorhang', 'ursprung')
     OR COALESCE(p_module_code, '') = '' THEN
    RETURN 0;
  END IF;
  INSERT INTO public.module_xp_awards (user_id, kind, module_code, xp)
  VALUES (p_user_id::text, p_kind, left(p_module_code, 80), amt)
  ON CONFLICT DO NOTHING;
  IF NOT FOUND THEN RETURN 0; END IF;
  IF amt > 0 THEN
    UPDATE public.profiles SET xp = COALESCE(xp, 0) + amt
     WHERE id = COALESCE(p_profile_id, p_user_id);
  END IF;
  RETURN amt;
END $$;
REVOKE ALL ON FUNCTION public.award_module_xp_once(uuid, uuid, text, text, integer)
  FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.award_module_xp_once(uuid, uuid, text, text, integer)
  TO service_role;

-- ── 6. Votes and achievements ─────────────────────────────────────────────
DO $$
DECLARE r record;
BEGIN
  IF to_regclass('public.prediction_votes') IS NULL THEN RETURN; END IF;
  FOR r IN SELECT policyname FROM pg_policies
           WHERE schemaname = 'public' AND tablename = 'prediction_votes'
             AND cmd IN ('INSERT', 'UPDATE', 'DELETE') LOOP
    EXECUTE format('DROP POLICY %I ON public.prediction_votes', r.policyname);
  END LOOP;
  CREATE POLICY prediction_votes_insert_own ON public.prediction_votes
    FOR INSERT TO authenticated WITH CHECK (user_id::text = auth.uid()::text);
  CREATE POLICY prediction_votes_update_own ON public.prediction_votes
    FOR UPDATE TO authenticated
    USING (user_id::text = auth.uid()::text) WITH CHECK (user_id::text = auth.uid()::text);
  REVOKE INSERT, UPDATE, DELETE ON public.prediction_votes FROM anon;
END $$;

CREATE OR REPLACE FUNCTION public.fn_unlock_achievement(
  p_user_id uuid,
  p_achievement_id text,
  p_title text,
  p_icon text
) RETURNS boolean
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, pg_temp AS $$
BEGIN
  -- People unlock only their own achievements; the server may do any.
  IF NOT public.caller_is_service() AND (auth.uid() IS NULL OR p_user_id IS DISTINCT FROM auth.uid()) THEN
    RETURN FALSE;
  END IF;
  IF COALESCE(p_achievement_id, '') !~ '^[A-Za-z0-9_:.-]{1,80}$' THEN
    RETURN FALSE;
  END IF;

  INSERT INTO user_achievements (user_id, achievement_id)
  VALUES (p_user_id, p_achievement_id)
  ON CONFLICT (user_id, achievement_id) DO NOTHING;

  IF NOT FOUND THEN RETURN FALSE; END IF;

  PERFORM fn_insert_notification_both(
    p_user_id, 'achievement',
    '🏆 Achievement freigeschaltet!',
    left(COALESCE(p_icon, ''), 8) || ' ' || left(COALESCE(p_title, ''), 120),
    jsonb_build_object('type', 'achievement', 'achievement_id', p_achievement_id)
  );
  RETURN TRUE;
END;
$$;
REVOKE ALL ON FUNCTION public.fn_unlock_achievement(uuid, text, text, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.fn_unlock_achievement(uuid, text, text, text) TO authenticated, service_role;

-- ── 7. Private profile fields ─────────────────────────────────────────────
-- Others may read every column except these. The owner reads the whole row
-- through my_profile(); the server key is not affected.
CREATE OR REPLACE FUNCTION public.private_profile_columns() RETURNS text[]
LANGUAGE sql IMMUTABLE SET search_path = '' AS $$
  SELECT ARRAY['full_name', 'first_name', 'last_name', 'birth_date', 'birth_time',
    'birth_place', 'birth_latitude', 'birth_longitude', 'birth_time_unknown',
    'birth_first_name', 'birth_middle_names', 'birth_last_name', 'gender',
    'timezone_offset_hours', 'email', 'phone', 'legacy_user_id', 'auth_uid']
$$;

-- The own old device id, for policies of other tables that used to read
-- profiles.legacy_user_id directly (that column is private now).
CREATE OR REPLACE FUNCTION public.my_legacy_user_id() RETURNS text
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT p.legacy_user_id FROM public.profiles p
  WHERE auth.uid() IS NOT NULL AND (p.id = auth.uid() OR p.auth_uid = auth.uid())
    AND p.legacy_user_id IS NOT NULL
  ORDER BY (p.id = auth.uid()) DESC
  LIMIT 1
$$;
REVOKE ALL ON FUNCTION public.my_legacy_user_id() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.my_legacy_user_id() TO authenticated, service_role;

-- Same rules as before (v96, v97), now through the helper.
DO $$
BEGIN
  IF to_regclass('public.notification_queue') IS NOT NULL THEN
    DROP POLICY IF EXISTS "notif_select_own_invisible" ON public.notification_queue;
    CREATE POLICY "notif_select_own_invisible" ON public.notification_queue
      FOR SELECT USING (
        user_id::text = auth.uid()::text
        OR (legacy_user_id IS NOT NULL AND legacy_user_id = public.my_legacy_user_id()));
  END IF;
  IF to_regclass('public.research_documents') IS NOT NULL THEN
    DROP POLICY IF EXISTS "documents_select_own" ON public.research_documents;
    CREATE POLICY "documents_select_own" ON public.research_documents
      FOR SELECT USING (
        user_id::text = auth.uid()::text
        OR (legacy_user_id IS NOT NULL AND legacy_user_id = public.my_legacy_user_id()));
  END IF;
  IF to_regclass('public.investigation_boards') IS NOT NULL THEN
    DROP POLICY IF EXISTS "boards_select_own" ON public.investigation_boards;
    CREATE POLICY "boards_select_own" ON public.investigation_boards
      FOR SELECT USING (
        user_id::text = auth.uid()::text
        OR (legacy_user_id IS NOT NULL AND legacy_user_id = public.my_legacy_user_id()));
  END IF;
END $$;

-- Any other rule that still reads the private columns of profiles directly
-- is named in the log, so it can be moved to the helpers.
DO $$
DECLARE r record;
BEGIN
  FOR r IN
    SELECT schemaname, tablename, policyname FROM pg_policies
    WHERE schemaname = 'public' AND tablename <> 'profiles'
      AND (COALESCE(qual, '') || COALESCE(with_check, '')) ~* 'profiles'
      AND (COALESCE(qual, '') || COALESCE(with_check, '')) ~* '(legacy_user_id|auth_uid|full_name|birth_)'
      AND (COALESCE(qual, '') || COALESCE(with_check, '')) !~* 'my_legacy_user_id'
  LOOP
    RAISE NOTICE 'policy %.% % reads private profile columns', r.schemaname, r.tablename, r.policyname;
  END LOOP;
END $$;

-- Run again after adding a column to profiles, so it becomes readable.
CREATE OR REPLACE FUNCTION public.apply_profile_column_grants() RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE cols text;
BEGIN
  SELECT string_agg(quote_ident(c.column_name), ', ' ORDER BY c.ordinal_position) INTO cols
  FROM information_schema.columns c
  WHERE c.table_schema = 'public' AND c.table_name = 'profiles'
    AND c.column_name <> ALL (public.private_profile_columns());
  -- Revoking the table right also drops older column rights.
  EXECUTE 'REVOKE SELECT ON public.profiles FROM anon, authenticated';
  IF cols IS NOT NULL THEN
    EXECUTE format('GRANT SELECT (%s) ON public.profiles TO anon, authenticated', cols);
  END IF;
END $$;
REVOKE ALL ON FUNCTION public.apply_profile_column_grants() FROM PUBLIC, anon, authenticated;
SELECT public.apply_profile_column_grants();

-- The own profile with all fields (also for an older row bound by auth_uid).
CREATE OR REPLACE FUNCTION public.my_profile() RETURNS jsonb
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT to_jsonb(p) FROM public.profiles p
  WHERE auth.uid() IS NOT NULL AND (p.id = auth.uid() OR p.auth_uid = auth.uid())
  ORDER BY (p.id = auth.uid()) DESC
  LIMIT 1
$$;
REVOKE ALL ON FUNCTION public.my_profile() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.my_profile() TO authenticated;

-- ── 8. Days in Germany for points ─────────────────────────────────────────
CREATE OR REPLACE FUNCTION public.berlin_today() RETURNS date
LANGUAGE sql STABLE SET search_path = '' AS $$
  SELECT (now() AT TIME ZONE 'Europe/Berlin')::date
$$;

DO $$
BEGIN
  IF to_regclass('public.point_events') IS NOT NULL THEN
    ALTER TABLE public.point_events ALTER COLUMN counted_on SET DEFAULT public.berlin_today();
  END IF;
END $$;

-- record_points as in v148, counted on the German day.
CREATE OR REPLACE FUNCTION public.record_points() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
BEGIN
  IF current_setting('wb.carried_over', true) = 'on' THEN RETURN NULL; END IF;
  INSERT INTO public.points_by_day AS d
  VALUES (NEW.id, public.berlin_today(), COALESCE(NEW.xp, 0) - COALESCE(OLD.xp, 0))
  ON CONFLICT (profile_id, day) DO UPDATE SET points = d.points + EXCLUDED.points;
  RETURN NULL;
END $$;

-- add_points as in v194, with the German day for the day limit.
CREATE OR REPLACE FUNCTION public.add_points(
  p_kind text, p_ref text, p_points integer, p_day date DEFAULT current_date,
  p_world text DEFAULT NULL
) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  me uuid := auth.uid();
  today date := public.berlin_today();
  worth integer := GREATEST(COALESCE(p_points, 0), 0);
  event_key text := p_kind || ':' || left(COALESCE(p_ref, ''), 80);
  on_day date := LEAST(GREATEST(COALESCE(p_day, today), today - 30), today + 1);
  in_world text := CASE WHEN p_world IN ('materie', 'energie', 'vorhang', 'ursprung') THEN p_world END;
  sum_now integer;
BEGIN
  PERFORM 1 FROM public.profiles WHERE id = me FOR UPDATE;
  IF NOT FOUND THEN RETURN NULL; END IF;
  IF p_kind = 'achievement' THEN
    worth := COALESCE(('{"first_search":10,"researcher_10":25,"researcher_50":100,"researcher_100":250,
      "first_read":10,"reader_25":50,"reader_100":150,"first_bookmark":10,"curator":75,
      "knowledge_seeker":200,"first_post":20,"social_butterfly":50,"commenter":75,"streak_7":100,
      "streak_30":300,"world_explorer":30,"tool_master":100,"perfectionist":1000,"spirit_first":15,
      "spirit_10":50,"spirit_50":150,"spirit_100":400,"spirit_seven_tools":250,"spirit_streak_7":100,
      "spirit_master_diviner":500,"numerology_pdf_first":10,"numerology_pdf_share_5":50,
      "numerology_quiz_lehrling":30,"numerology_quiz_geselle":60,"numerology_quiz_meister":120,
      "numerology_quiz_guru":250,"profile_complete":20,"early_bird":20,"night_owl":20,
      "portal_entdecker":10,"farb_meister":25,"welten_reisender":15,"golden_portal":50,
      "hidden_facts_scholar":20,"lektionen_10":30,"lektionen_50":150,"lehre_ganz":50,
      "lehren_5":250,"buch_ganz":150,"buecher_5":500,"akten_10":50,"symbole_25":50,
      "mini_game_champion":30,"weltreisender":100}'::jsonb ->> p_ref)::integer, 0);
    in_world := NULL;
  ELSIF p_kind = 'start' THEN
    worth := CASE WHEN p_ref IN ('app', 'materie', 'energie')
      THEN LEAST(worth, 2000) ELSE 0 END;
    in_world := CASE WHEN p_ref IN ('materie', 'energie') THEN p_ref END;
  ELSIF p_kind IN ('activity', 'once') THEN
    worth := LEAST(worth, CASE p_kind WHEN 'once' THEN 100 ELSE 20 END,
      300 - COALESCE((SELECT sum(points) FROM public.point_events
        WHERE profile_id = me AND COALESCE(counted_on, day) = today
          AND (key LIKE 'activity:%' OR key LIKE 'once:%')), 0));
    IF p_kind = 'activity' THEN event_key := event_key || ':' || on_day; END IF;
  ELSE
    worth := 0;
  END IF;
  IF worth > 0 THEN
    INSERT INTO public.point_events (profile_id, key, day, points, world, counted_on)
    VALUES (me, event_key, on_day, worth, in_world, today)
    ON CONFLICT DO NOTHING;
    IF NOT FOUND THEN worth := 0; END IF;
  END IF;
  IF worth > 0 THEN
    PERFORM set_config('wb.carried_over', CASE p_kind WHEN 'start' THEN 'on' ELSE 'off' END, true);
    UPDATE public.profiles SET xp = COALESCE(xp, 0) + worth WHERE id = me;
  END IF;
  SELECT xp INTO sum_now FROM public.profiles WHERE id = me;
  RETURN jsonb_build_object('added', GREATEST(worth, 0), 'total', COALESCE(sum_now, 0));
END $$;

-- my_world_stats as in v190, with the German day for week and streak.
CREATE OR REPLACE FUNCTION public.my_world_stats(p_world text)
RETURNS jsonb
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  WITH mine AS (
    SELECT e.key, COALESCE(e.counted_on, e.day) AS day, e.points,
      e.key LIKE 'start:%' AS carried FROM public.point_events e
    WHERE e.profile_id = auth.uid() AND e.world = p_world
  ), days AS (
    SELECT DISTINCT day FROM mine WHERE NOT carried
  ), run AS (
    SELECT count(*)::integer AS n FROM (
      SELECT day, day - (row_number() OVER (ORDER BY day))::integer AS grp FROM days
    ) g WHERE grp = (
      SELECT day - (row_number() OVER (ORDER BY day))::integer FROM days
      ORDER BY day DESC LIMIT 1)
      AND (SELECT max(day) FROM days) >= public.berlin_today() - 1
  )
  SELECT jsonb_build_object(
    'points', COALESCE((SELECT sum(points) FROM mine), 0),
    'week', COALESCE((SELECT sum(points) FROM mine
      WHERE NOT carried AND day > public.berlin_today() - 7), 0),
    'active_days', (SELECT count(*) FROM days),
    'streak', COALESCE((SELECT n FROM run), 0),
    'kinds', COALESCE((
      SELECT jsonb_object_agg(kind, c) FROM (
        SELECT split_part(split_part(key, ':', 2), '_', 1) AS kind, count(*) AS c
        FROM mine GROUP BY 1) k), '{}'::jsonb),
    'by_day', COALESCE((
      SELECT jsonb_object_agg(day::text, pts) FROM (
        SELECT day, sum(points)::integer AS pts FROM mine
        WHERE NOT carried AND day > public.berlin_today() - 90 GROUP BY day) d), '{}'::jsonb))
  WHERE auth.uid() IS NOT NULL
    AND p_world IN ('materie', 'energie', 'vorhang', 'ursprung')
$$;

REVOKE ALL ON FUNCTION public.add_points(text, text, integer, date, text),
  public.my_world_stats(text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.add_points(text, text, integer, date, text),
  public.my_world_stats(text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.berlin_today(), public.caller_is_service() TO anon, authenticated, service_role;
