-- Rank of the team for direct database writes, points and blocks for people
-- whose profile is bound to a new sign-in. Runs again on every push.

-- ── 1. The profile behind the sign-in ─────────────────────────────────────
-- A bound profile wins over the nameless row a new installation creates.
CREATE OR REPLACE FUNCTION public.my_profile_id() RETURNS uuid
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT COALESCE((
    SELECT p.id FROM public.profiles p
    WHERE p.id = auth.uid() OR p.auth_uid = auth.uid()
    ORDER BY (p.id = auth.uid() AND COALESCE(p.username, '') NOT LIKE 'user\_%' AND COALESCE(p.username, '') <> '') DESC,
      (p.auth_uid = auth.uid()) IS TRUE DESC
    LIMIT 1), auth.uid())
$$;
REVOKE ALL ON FUNCTION public.my_profile_id() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.my_profile_id() TO authenticated, service_role;

-- ── 2. Points belong to that profile ──────────────────────────────────────
-- The functions of v190/v205 stay as they are; only "who am I" changes, and
-- a daily task is worth what the app promises for it (at most 60).
DO $$
DECLARE f record; src text;
BEGIN
  FOR f IN SELECT p.oid, p.proname FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
           WHERE n.nspname = 'public'
             AND p.proname IN ('add_points', 'my_points', 'save_achievement_progress', 'my_world_stats', 'points_board') LOOP
    src := pg_get_functiondef(f.oid);
    src := replace(src, 'me uuid := auth.uid()', 'me uuid := public.my_profile_id()');
    src := replace(src, 'p.id = auth.uid()', 'p.id = public.my_profile_id()');
    src := replace(src, 'c.id = auth.uid()', 'c.id = public.my_profile_id()');
    src := replace(src, 'r.id = auth.uid()', 'r.id = public.my_profile_id()');
    src := replace(src, 'e.profile_id = auth.uid()', 'e.profile_id = public.my_profile_id()');
    IF f.proname = 'add_points' THEN
      src := replace(src, 'CASE p_kind WHEN ''once'' THEN 100 ELSE 20 END',
        'CASE WHEN p_kind = ''once'' THEN 100 WHEN p_ref LIKE ''challenge\_%'' THEN 60 ELSE 20 END');
    END IF;
    EXECUTE src;
  END LOOP;
END $$;

-- ── 3. The team acts only on people below its own rank ────────────────────
CREATE OR REPLACE FUNCTION public.role_rank(p_role text) RETURNS integer
LANGUAGE sql IMMUTABLE SET search_path = '' AS $$
  SELECT CASE lower(replace(COALESCE(p_role, ''), '-', '_'))
    WHEN 'root_admin' THEN 3 WHEN 'root' THEN 3 WHEN 'admin' THEN 2
    WHEN 'moderator' THEN 1 WHEN 'mod' THEN 1 WHEN 'content_editor' THEN 1 ELSE 0 END
$$;

CREATE OR REPLACE FUNCTION public.chat_may_moderate(p_author text) RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT public.chat_moderator() AND (
    (SELECT max(public.role_rank(p.role)) FROM public.profiles p
      WHERE p.id = auth.uid() OR p.auth_uid = auth.uid())
    > COALESCE((SELECT max(public.role_rank(p.role)) FROM public.profiles p
        WHERE p.id::text = p_author OR p.auth_uid::text = p_author), 0)
    OR EXISTS (SELECT 1 FROM public.profiles p
      WHERE (p.id = auth.uid() OR p.auth_uid = auth.uid()) AND public.role_rank(p.role) = 3))
$$;
REVOKE ALL ON FUNCTION public.chat_may_moderate(text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.chat_may_moderate(text) TO authenticated, service_role;

DO $$
BEGIN
  IF to_regclass('public.chat_messages') IS NOT NULL THEN
    DROP POLICY IF EXISTS chat_messages_admin_update ON public.chat_messages;
    CREATE POLICY chat_messages_admin_update ON public.chat_messages
      FOR UPDATE TO authenticated
      USING (public.chat_may_moderate(user_id::text))
      WITH CHECK (public.chat_may_moderate(user_id::text));
    DROP POLICY IF EXISTS chat_messages_admin_delete ON public.chat_messages;
    CREATE POLICY chat_messages_admin_delete ON public.chat_messages
      FOR DELETE TO authenticated
      USING (public.chat_may_moderate(user_id::text));
  END IF;
  -- Blocks, bans and requests are written by the server only (it checks the
  -- rank and keeps the log); the app never writes them itself.
  IF to_regclass('public.admin_bans') IS NOT NULL THEN
    DROP POLICY IF EXISTS "admin_bans_write" ON public.admin_bans;
  END IF;
  IF to_regclass('public.user_restrictions') IS NOT NULL THEN
    DROP POLICY IF EXISTS "user_restrictions_write" ON public.user_restrictions;
  END IF;
  IF to_regclass('public.account_requests') IS NOT NULL THEN
    DROP POLICY IF EXISTS "account_requests_write" ON public.account_requests;
  END IF;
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
     AND (user_id::text = auth.uid()::text OR public.chat_may_moderate(user_id::text));
END $$;

-- ── 4. Blocks also hold for a bound sign-in ───────────────────────────────
DO $do$
BEGIN
  IF to_regclass('public.admin_bans') IS NULL OR to_regclass('public.user_restrictions') IS NULL THEN RETURN; END IF;
  EXECUTE $f$
CREATE OR REPLACE FUNCTION public.member_blocked(member uuid, live boolean) RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  WITH me AS (
    SELECT member::text AS key, NULL::text AS username, false AS banned
    UNION ALL
    SELECT k.key, p.username,
      COALESCE(p.is_banned, false) OR COALESCE(p.shadow_banned, false) OR COALESCE(p.muted_until > now(), false)
    FROM public.profiles p
    CROSS JOIN LATERAL (VALUES (p.id::text), (COALESCE(p.legacy_user_id, p.id::text))) AS k(key)
    WHERE p.id = member OR p.auth_uid = member
  )
  SELECT EXISTS (SELECT 1 FROM me WHERE banned)
    OR EXISTS (
      SELECT 1 FROM public.admin_bans b JOIN me ON b.user_id = me.key OR b.username = me.username
      WHERE b.is_permanent OR b.expires_at IS NULL OR b.expires_at > now())
    OR EXISTS (
      SELECT 1 FROM public.user_restrictions r JOIN me ON r.user_id = me.key OR r.username = me.username
      WHERE (r.scope IN ('all', 'chat', 'shadow_mute') OR (live AND r.scope = 'livestream'))
        AND (r.is_permanent OR r.expires_at IS NULL OR r.expires_at > now()));
$$
  $f$;
  REVOKE ALL ON FUNCTION public.member_blocked(uuid, boolean) FROM PUBLIC, anon, authenticated;
  GRANT EXECUTE ON FUNCTION public.member_blocked(uuid, boolean) TO service_role;
END $do$;

-- ── 5. The same live date only once (two people pressing at the same time) ─
DO $do$
BEGIN
  IF to_regclass('public.live_schedules') IS NULL THEN RETURN; END IF;
  EXECUTE $f$
CREATE OR REPLACE FUNCTION public.live_date_once() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
BEGIN
  PERFORM pg_advisory_xact_lock(hashtext('live:' || NEW.world || NEW.starts_at::text));
  IF EXISTS (SELECT 1 FROM public.live_schedules s
      WHERE s.world = NEW.world AND s.topic = NEW.topic AND s.starts_at = NEW.starts_at) THEN
    RAISE EXCEPTION 'Dieser Termin steht schon fest.' USING ERRCODE = 'unique_violation';
  END IF;
  RETURN NEW;
END $$
  $f$;
  DROP TRIGGER IF EXISTS live_schedules_once ON public.live_schedules;
  CREATE TRIGGER live_schedules_once BEFORE INSERT ON public.live_schedules
    FOR EACH ROW EXECUTE FUNCTION public.live_date_once();
END $do$;

-- ── 6. Switched-off notifications: the person writes the own row, the server
--      finds it by profile or by sign-in ─────────────────────────────────────
DO $do$
BEGIN
  IF to_regclass('public.user_push_preferences') IS NULL THEN RETURN; END IF;
  DROP POLICY IF EXISTS user_push_pref_self ON public.user_push_preferences;
  CREATE POLICY user_push_pref_self ON public.user_push_preferences
    FOR ALL TO authenticated
    USING (user_id = (SELECT auth.uid())) WITH CHECK (user_id = (SELECT auth.uid()) AND legacy_user_id IS NULL);
  GRANT SELECT ON public.user_push_preferences TO authenticated;
  GRANT INSERT (user_id, disabled_types, updated_at) ON public.user_push_preferences TO authenticated;
  GRANT UPDATE (disabled_types, updated_at) ON public.user_push_preferences TO authenticated;
  EXECUTE $f$
CREATE OR REPLACE FUNCTION public.push_choice(p_person text) RETURNS jsonb
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  WITH ids AS (
    SELECT p_person AS id
    UNION SELECT p.auth_uid::text FROM public.profiles p WHERE p.id::text = p_person AND p.auth_uid IS NOT NULL
    UNION SELECT p.id::text FROM public.profiles p WHERE p.auth_uid::text = p_person
  ), mine AS (
    SELECT u.disabled_types, u.dnd_until FROM public.user_push_preferences u
    WHERE u.user_id::text IN (SELECT id FROM ids) OR u.legacy_user_id = p_person
  )
  SELECT jsonb_build_object(
    'disabled_types', COALESCE((SELECT jsonb_agg(DISTINCT t) FROM mine, unnest(mine.disabled_types) AS t), '[]'::jsonb),
    'dnd_until', (SELECT max(dnd_until) FROM mine))
$$
  $f$;
  REVOKE ALL ON FUNCTION public.push_choice(text) FROM PUBLIC, anon, authenticated;
  GRANT EXECUTE ON FUNCTION public.push_choice(text) TO service_role;
END $do$;
