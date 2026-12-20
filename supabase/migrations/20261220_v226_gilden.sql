-- v226: Guilds. People join, lead and leave only through the functions below,
-- which check every rule. Idempotent, runs again on every push.
--
--  1. Rows belong to the profile (not to one sign-in), so a guild survives a
--     new installation and goes away together with the account.
--  2. The app writes nothing into the tables itself.
--  3. Number of members and leader always follow the real member rows.
--  4. Functions for the app.

-- ── 1. Who a row belongs to ───────────────────────────────────────────────
-- The named profile behind a profile id or a sign-in, like my_profile_id().
CREATE OR REPLACE FUNCTION public.guild_person(p_id uuid) RETURNS uuid
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT p.id FROM public.profiles p
  WHERE p.id = p_id OR p.auth_uid = p_id
  ORDER BY (p.id = p_id AND COALESCE(p.username, '') NOT LIKE 'user\_%' AND COALESCE(p.username, '') <> '') DESC,
    (p.auth_uid = p_id) IS TRUE DESC
  LIMIT 1
$$;
REVOKE ALL ON FUNCTION public.guild_person(uuid) FROM PUBLIC, anon, authenticated;

DO $$
DECLARE c record;
BEGIN
  IF to_regclass('public.guilds') IS NULL OR to_regclass('public.guild_members') IS NULL
     OR to_regclass('public.guild_challenges') IS NULL
     OR to_regclass('public.guild_challenge_progress') IS NULL THEN RETURN; END IF;

  -- The old links led to auth.users; a bound profile has no row there.
  FOR c IN SELECT con.conname, con.conrelid::regclass AS tab FROM pg_constraint con
           WHERE con.contype = 'f' AND con.confrelid = to_regclass('auth.users')
             AND con.conrelid IN ('public.guilds'::regclass, 'public.guild_members'::regclass,
               'public.guild_challenge_progress'::regclass) LOOP
    EXECUTE format('ALTER TABLE %s DROP CONSTRAINT %I', c.tab, c.conname);
  END LOOP;
  ALTER TABLE public.guilds ALTER COLUMN leader_id DROP NOT NULL;

  CREATE TABLE IF NOT EXISTS public.guild_requests (
    guild_id   uuid NOT NULL REFERENCES public.guilds(id) ON DELETE CASCADE,
    user_id    uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    created_at timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (guild_id, user_id)
  );
  CREATE INDEX IF NOT EXISTS guild_requests_user_idx ON public.guild_requests (user_id);
  -- Whoever was removed by the lead comes back only with the lead's consent.
  CREATE TABLE IF NOT EXISTS public.guild_removals (
    guild_id   uuid NOT NULL REFERENCES public.guilds(id) ON DELETE CASCADE,
    user_id    uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    created_at timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (guild_id, user_id)
  );
  CREATE INDEX IF NOT EXISTS guild_removals_user_idx ON public.guild_removals (user_id);

  -- Rows of a sign-in move to the profile bound to it.
  DELETE FROM public.guild_members m
    WHERE public.guild_person(m.user_id) IS NULL
       OR (public.guild_person(m.user_id) <> m.user_id AND EXISTS (
            SELECT 1 FROM public.guild_members o
            WHERE o.guild_id = m.guild_id AND o.user_id = public.guild_person(m.user_id)));
  UPDATE public.guild_members SET user_id = public.guild_person(user_id)
    WHERE user_id <> public.guild_person(user_id);
  DELETE FROM public.guild_challenge_progress m
    WHERE public.guild_person(m.user_id) IS NULL
       OR (public.guild_person(m.user_id) <> m.user_id AND EXISTS (
            SELECT 1 FROM public.guild_challenge_progress o
            WHERE o.challenge_id = m.challenge_id AND o.user_id = public.guild_person(m.user_id)));
  UPDATE public.guild_challenge_progress SET user_id = public.guild_person(user_id)
    WHERE user_id <> public.guild_person(user_id);
  UPDATE public.guilds SET leader_id = public.guild_person(leader_id)
    WHERE leader_id IS DISTINCT FROM public.guild_person(leader_id);

  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'guilds_leader_profile_fk') THEN
    ALTER TABLE public.guilds ADD CONSTRAINT guilds_leader_profile_fk
      FOREIGN KEY (leader_id) REFERENCES public.profiles(id) ON DELETE SET NULL;
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'guild_members_profile_fk') THEN
    ALTER TABLE public.guild_members ADD CONSTRAINT guild_members_profile_fk
      FOREIGN KEY (user_id) REFERENCES public.profiles(id) ON DELETE CASCADE;
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'guild_progress_profile_fk') THEN
    ALTER TABLE public.guild_challenge_progress ADD CONSTRAINT guild_progress_profile_fk
      FOREIGN KEY (user_id) REFERENCES public.profiles(id) ON DELETE CASCADE;
  END IF;
END $$;

-- ── 2. Tables closed for direct access ────────────────────────────────────
-- The trigger also holds while older migrations re-create their policies.
CREATE OR REPLACE FUNCTION public.guild_server_only() RETURNS trigger
LANGUAGE plpgsql SET search_path = '' AS $$
BEGIN
  IF current_user IN ('anon', 'authenticated') THEN
    RAISE EXCEPTION 'Das geht nur über die Gilden-Seite.' USING ERRCODE = '42501';
  END IF;
  IF TG_OP = 'DELETE' THEN RETURN OLD; END IF;
  RETURN NEW;
END $$;

DO $$
DECLARE t text; r record;
BEGIN
  FOREACH t IN ARRAY ARRAY['guilds', 'guild_members', 'guild_challenges',
    'guild_challenge_progress', 'guild_requests', 'guild_removals', 'guild_quests'] LOOP
    IF to_regclass('public.' || t) IS NULL THEN CONTINUE; END IF;
    EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY', t);
    FOR r IN SELECT policyname FROM pg_policies WHERE schemaname = 'public' AND tablename = t LOOP
      EXECUTE format('DROP POLICY %I ON public.%I', r.policyname, t);
    END LOOP;
    EXECUTE format('REVOKE ALL ON public.%I FROM anon, authenticated', t);
    EXECUTE format('GRANT ALL ON public.%I TO service_role', t);
    EXECUTE format('DROP TRIGGER IF EXISTS a0_guild_server_only ON public.%I', t);
    EXECUTE format('CREATE TRIGGER a0_guild_server_only BEFORE INSERT OR UPDATE OR DELETE ON public.%I
      FOR EACH ROW EXECUTE FUNCTION public.guild_server_only()', t);
  END LOOP;
END $$;

-- ── 3. Count and leader follow the member rows ────────────────────────────
CREATE OR REPLACE FUNCTION public.guild_follow_members() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  g uuid := CASE WHEN TG_OP = 'DELETE' THEN OLD.guild_id ELSE NEW.guild_id END;
  n integer;
  head uuid;
BEGIN
  PERFORM 1 FROM public.guilds WHERE id = g FOR UPDATE;
  IF NOT FOUND THEN RETURN NULL; END IF;  -- the whole guild is being deleted
  SELECT count(*) INTO n FROM public.guild_members WHERE guild_id = g;
  IF n = 0 THEN
    DELETE FROM public.guilds WHERE id = g;
    RETURN NULL;
  END IF;
  SELECT user_id INTO head FROM public.guild_members
    WHERE guild_id = g AND role = 'leader' ORDER BY joined_at, id LIMIT 1;
  IF head IS NULL THEN
    -- The leader is gone: the longest-serving helper takes over, otherwise
    -- the longest-serving member.
    SELECT user_id INTO head FROM public.guild_members
      WHERE guild_id = g ORDER BY (role = 'elder') DESC, joined_at, id LIMIT 1;
    UPDATE public.guild_members SET role = 'leader' WHERE guild_id = g AND user_id = head;
  END IF;
  UPDATE public.guilds SET member_count = n, leader_id = head
    WHERE id = g AND (member_count IS DISTINCT FROM n OR leader_id IS DISTINCT FROM head);
  RETURN NULL;
END $$;
REVOKE ALL ON FUNCTION public.guild_follow_members() FROM PUBLIC, anon, authenticated;

DO $$
BEGIN
  IF to_regclass('public.guild_members') IS NULL OR to_regclass('public.guilds') IS NULL THEN RETURN; END IF;
  -- The trigger waits until founder and roles are right: an older row that
  -- only claims to lead must not win over the leader of record.
  DROP TRIGGER IF EXISTS guild_follow_members ON public.guild_members;

  -- Older guilds: the founder was never a member row of his own.
  INSERT INTO public.guild_members (guild_id, user_id, role)
    SELECT g.id, g.leader_id, 'leader' FROM public.guilds g WHERE g.leader_id IS NOT NULL
      AND NOT EXISTS (SELECT 1 FROM public.guild_members m WHERE m.guild_id = g.id AND m.user_id = g.leader_id)
    ON CONFLICT DO NOTHING;
  -- Only the leader of record keeps that role.
  UPDATE public.guild_members m SET role = CASE WHEN m.user_id = g.leader_id THEN 'leader' ELSE 'member' END
    FROM public.guilds g WHERE g.id = m.guild_id AND g.leader_id IS NOT NULL
      AND (m.role = 'leader') IS DISTINCT FROM (m.user_id = g.leader_id);
  CREATE TRIGGER guild_follow_members AFTER INSERT OR UPDATE OF role OR DELETE ON public.guild_members
    FOR EACH ROW EXECUTE FUNCTION public.guild_follow_members();
  -- Guilds whose leader has no account any more: the trigger picks the next.
  UPDATE public.guild_members m SET role = m.role FROM public.guilds g
    WHERE g.id = m.guild_id AND g.leader_id IS NULL;
  UPDATE public.guilds g SET member_count = c.n
    FROM (SELECT guild_id, count(*)::integer AS n FROM public.guild_members GROUP BY guild_id) c
    WHERE c.guild_id = g.id AND g.member_count IS DISTINCT FROM c.n;
  DELETE FROM public.guilds g WHERE NOT EXISTS (SELECT 1 FROM public.guild_members m WHERE m.guild_id = g.id);
END $$;

-- ── 4. Functions for the app ──────────────────────────────────────────────
-- Messages raised with P0001 are German sentences the app shows as they are.

-- The own profile; p_area also checks the blocks set by the team.
CREATE OR REPLACE FUNCTION public.guild_me(p_area text DEFAULT NULL) RETURNS uuid
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE me uuid; ids text[]; names text[];
BEGIN
  IF auth.uid() IS NULL THEN RAISE EXCEPTION 'Bitte melde dich zuerst an.'; END IF;
  SELECT p.id INTO me FROM public.profiles p
    WHERE p.id = public.guild_person(auth.uid()) AND COALESCE(p.username, '') <> ''
      AND p.username NOT LIKE 'user\_%';
  IF p_area IS NULL THEN RETURN me; END IF;
  IF me IS NULL THEN RAISE EXCEPTION 'Gib dir zuerst in deinem Profil einen Namen.'; END IF;
  SELECT array_agg(p.id::text), array_agg(p.username) FILTER (WHERE p.username <> '')
    INTO ids, names FROM public.profiles p WHERE p.id = auth.uid() OR p.auth_uid = auth.uid();
  IF public.area_blocked(COALESCE(ids, '{}') || auth.uid()::text, COALESCE(names, '{}'), p_area) THEN
    RAISE EXCEPTION 'Dieser Bereich ist gerade für dich gesperrt.';
  END IF;
  RETURN me;
END $$;

CREATE OR REPLACE FUNCTION public.guild_role(p_guild uuid, p_person uuid) RETURNS text
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
BEGIN
  RETURN (SELECT m.role FROM public.guild_members m WHERE m.guild_id = p_guild AND m.user_id = p_person);
END $$;

-- A notice in the bell and on the phone; a failure never stops the action.
CREATE OR REPLACE FUNCTION public.guild_notice(p_person uuid, p_title text, p_body text, p_guild uuid) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
BEGIN
  IF p_person IS NULL THEN RETURN; END IF;
  PERFORM public.fn_insert_notification_both(p_person, 'system', p_title, p_body,
    jsonb_build_object('type', 'guild', 'guild_id', p_guild));
EXCEPTION WHEN others THEN
  RAISE WARNING 'guild_notice: %', SQLERRM;
END $$;

CREATE OR REPLACE FUNCTION public.guild_texts_ok(p_name text, p_description text, p_max integer, p_icon text, p_color text)
RETURNS void LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
BEGIN
  IF length(p_name) < 3 OR length(p_name) > 40 THEN
    RAISE EXCEPTION 'Der Name braucht 3 bis 40 Zeichen.';
  END IF;
  IF public.reserved_name(p_name) AND NOT public.chat_moderator() THEN
    RAISE EXCEPTION 'Dieser Name ist für das Team reserviert.';
  END IF;
  IF length(p_description) > 300 THEN
    RAISE EXCEPTION 'Die Beschreibung darf höchstens 300 Zeichen lang sein.';
  END IF;
  IF p_max IS NULL OR p_max < 2 OR p_max > 50 THEN
    RAISE EXCEPTION 'Eine Gilde hat Platz für 2 bis 50 Mitglieder.';
  END IF;
  IF COALESCE(p_icon, '') !~ '^[a-z_]{1,40}$' OR COALESCE(p_color, '') !~ '^#[0-9A-Fa-f]{6}$' THEN
    RAISE EXCEPTION 'Dieses Zeichen gibt es nicht.';
  END IF;
END $$;

CREATE OR REPLACE FUNCTION public.guild_list(p_world text DEFAULT NULL) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE me uuid := public.guild_me();
BEGIN
  RETURN COALESCE((SELECT jsonb_agg(row_to_json(x)::jsonb ORDER BY (x.my_role IS NOT NULL) DESC, x.members DESC, x.name)
    FROM (
      SELECT g.id, g.name, g.description, g.world, g.member_count AS members, g.max_members,
        COALESCE(g.is_public, true) AS open, g.emblem_icon, g.emblem_color,
        (SELECT COALESCE(NULLIF(p.username, ''), 'Mitglied') FROM public.profiles p WHERE p.id = g.leader_id) AS leader,
        public.guild_role(g.id, me) AS my_role,
        EXISTS (SELECT 1 FROM public.guild_requests q WHERE q.guild_id = g.id AND q.user_id = me) AS requested,
        (SELECT count(*) FROM public.guild_challenges t
          WHERE t.guild_id = g.id AND public.berlin_today() BETWEEN t.start_date AND t.end_date) AS running
      FROM public.guilds g WHERE p_world IS NULL OR g.world = p_world
      ORDER BY (public.guild_role(g.id, me) IS NOT NULL) DESC, g.member_count DESC LIMIT 300
    ) x), '[]'::jsonb);
END $$;

CREATE OR REPLACE FUNCTION public.guild_page(p_guild uuid) RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  me uuid := public.guild_me();
  mine text;
  team boolean := public.chat_moderator();
  g record;
  leads boolean;
BEGIN
  SELECT * INTO g FROM public.guilds WHERE id = p_guild;
  IF NOT FOUND THEN RAISE EXCEPTION 'Diese Gilde gibt es nicht mehr.'; END IF;
  mine := public.guild_role(p_guild, me);
  leads := COALESCE(mine IN ('leader', 'elder'), false);
  RETURN jsonb_build_object(
    'id', g.id, 'name', g.name, 'description', g.description, 'world', g.world,
    'members', g.member_count, 'max_members', g.max_members, 'open', COALESCE(g.is_public, true),
    'emblem_icon', g.emblem_icon, 'emblem_color', g.emblem_color, 'my_role', mine, 'team', team,
    'leader', (SELECT COALESCE(NULLIF(p.username, ''), 'Mitglied') FROM public.profiles p WHERE p.id = g.leader_id),
    'requested', EXISTS (SELECT 1 FROM public.guild_requests q WHERE q.guild_id = g.id AND q.user_id = me),
    -- A closed guild shows its people only to members and the team.
    'people', CASE WHEN COALESCE(g.is_public, true) OR mine IS NOT NULL OR team THEN COALESCE((
      SELECT jsonb_agg(jsonb_build_object('id', m.user_id, 'role', m.role, 'joined_at', m.joined_at,
          'name', COALESCE(NULLIF(p.username, ''), 'Mitglied'), 'avatar', p.avatar_url, 'me', m.user_id = me)
        ORDER BY CASE m.role WHEN 'leader' THEN 0 WHEN 'elder' THEN 1 ELSE 2 END, m.joined_at)
      FROM public.guild_members m JOIN public.profiles p ON p.id = m.user_id
      WHERE m.guild_id = g.id), '[]'::jsonb) END,
    'requests', CASE WHEN leads THEN COALESCE((
      SELECT jsonb_agg(jsonb_build_object('id', q.user_id, 'joined_at', q.created_at,
          'name', COALESCE(NULLIF(p.username, ''), 'Mitglied'), 'avatar', p.avatar_url) ORDER BY q.created_at)
      FROM public.guild_requests q JOIN public.profiles p ON p.id = q.user_id
      WHERE q.guild_id = g.id), '[]'::jsonb) ELSE '[]'::jsonb END,
    'tasks', COALESCE((
      SELECT jsonb_agg(jsonb_build_object('id', t.id, 'title', t.title, 'description', t.description,
          'type', t.challenge_type, 'start', t.start_date, 'end', t.end_date, 'goal', GREATEST(COALESCE(t.goal_value, 1), 1),
          'reward', t.reward_xp, 'running', public.berlin_today() BETWEEN t.start_date AND t.end_date,
          'finished', (SELECT count(*) FROM public.guild_challenge_progress c
            JOIN public.guild_members m ON m.guild_id = g.id AND m.user_id = c.user_id
            WHERE c.challenge_id = t.id AND c.completed),
          'value', COALESCE((SELECT c.current_value FROM public.guild_challenge_progress c
            WHERE c.challenge_id = t.id AND c.user_id = me), 0),
          'done', EXISTS (SELECT 1 FROM public.guild_challenge_progress c
            WHERE c.challenge_id = t.id AND c.user_id = me AND c.completed),
          'progress', CASE WHEN mine IS NULL THEN '[]'::jsonb ELSE COALESCE((
            SELECT jsonb_agg(jsonb_build_object('id', c.user_id, 'value', c.current_value, 'done', c.completed,
                'name', COALESCE(NULLIF(p.username, ''), 'Mitglied'), 'avatar', p.avatar_url, 'me', c.user_id = me)
              ORDER BY c.current_value DESC, p.username)
            FROM public.guild_challenge_progress c
            JOIN public.guild_members m ON m.guild_id = g.id AND m.user_id = c.user_id
            JOIN public.profiles p ON p.id = c.user_id
            WHERE c.challenge_id = t.id), '[]'::jsonb) END)
        ORDER BY t.end_date DESC, t.created_at DESC)
      FROM public.guild_challenges t WHERE t.guild_id = g.id), '[]'::jsonb));
END $$;

CREATE OR REPLACE FUNCTION public.guild_create(
  p_name text, p_description text, p_world text, p_max integer, p_open boolean, p_icon text, p_color text
) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  me uuid := public.guild_me('chat');
  nam text := regexp_replace(trim(COALESCE(p_name, '')), '\s+', ' ', 'g');
  des text := trim(COALESCE(p_description, ''));
  new_id uuid;
BEGIN
  PERFORM public.guild_texts_ok(nam, des, p_max, p_icon, p_color);
  IF COALESCE(p_world, '') NOT IN ('materie', 'energie', 'vorhang', 'ursprung') THEN
    RAISE EXCEPTION 'Bitte wähle eine Welt.';
  END IF;
  PERFORM pg_advisory_xact_lock(hashtext('guild_create'));
  IF EXISTS (SELECT 1 FROM public.guilds g WHERE lower(g.name) = lower(nam)) THEN
    RAISE EXCEPTION 'Diesen Namen gibt es schon.';
  END IF;
  IF (SELECT count(*) FROM public.guilds g WHERE g.leader_id = me) >= 3 THEN
    RAISE EXCEPTION 'Du leitest schon drei Gilden. Mehr geht nicht.';
  END IF;
  INSERT INTO public.guilds (name, description, world, leader_id, max_members, member_count, emblem_icon, emblem_color, is_public)
    VALUES (nam, des, p_world, me, p_max, 1, p_icon, p_color, COALESCE(p_open, true))
    RETURNING id INTO new_id;
  INSERT INTO public.guild_members (guild_id, user_id, role) VALUES (new_id, me, 'leader');
  RETURN new_id;
END $$;

CREATE OR REPLACE FUNCTION public.guild_edit(
  p_guild uuid, p_name text, p_description text, p_max integer, p_open boolean, p_icon text, p_color text
) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  me uuid := public.guild_me('chat');
  nam text := regexp_replace(trim(COALESCE(p_name, '')), '\s+', ' ', 'g');
  des text := trim(COALESCE(p_description, ''));
BEGIN
  PERFORM public.guild_texts_ok(nam, des, p_max, p_icon, p_color);
  PERFORM pg_advisory_xact_lock(hashtext('guild_create'));
  PERFORM 1 FROM public.guilds WHERE id = p_guild FOR UPDATE;
  IF public.guild_role(p_guild, me) IS DISTINCT FROM 'leader' THEN
    RAISE EXCEPTION 'Das darf nur, wer die Gilde leitet.';
  END IF;
  IF EXISTS (SELECT 1 FROM public.guilds g WHERE lower(g.name) = lower(nam) AND g.id <> p_guild) THEN
    RAISE EXCEPTION 'Diesen Namen gibt es schon.';
  END IF;
  IF (SELECT count(*) FROM public.guild_members m WHERE m.guild_id = p_guild) > p_max THEN
    RAISE EXCEPTION 'Es sind schon mehr Mitglieder da, als dann Platz hätten.';
  END IF;
  UPDATE public.guilds SET name = nam, description = des, max_members = p_max,
    is_public = COALESCE(p_open, true), emblem_icon = p_icon, emblem_color = p_color WHERE id = p_guild;
END $$;

-- Takes one person in, or says why not. The guild row stays locked, so two
-- people cannot take the last place at the same time.
CREATE OR REPLACE FUNCTION public.guild_take_in(p_guild uuid, p_person uuid) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE places integer; ids text[]; names text[];
BEGIN
  -- Also when somebody else lets the person in: a block of the team holds for
  -- the profile, the sign-in bound to it and the name.
  SELECT array_agg(q.id::text) || array_remove(array_agg(q.auth_uid::text), NULL),
      COALESCE(array_agg(q.username) FILTER (WHERE q.username <> ''), '{}')
    INTO ids, names FROM public.profiles p
    JOIN public.profiles q ON q.id = p.id OR q.id = p.auth_uid WHERE p.id = p_person;
  IF ids IS NULL THEN RAISE EXCEPTION 'Dieses Konto gibt es nicht mehr.'; END IF;
  IF public.area_blocked(ids, names, 'all') THEN
    RAISE EXCEPTION 'Diese Person ist gerade gesperrt und kann nicht beitreten.';
  END IF;
  SELECT COALESCE(max_members, 12) INTO places FROM public.guilds WHERE id = p_guild FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'Diese Gilde gibt es nicht mehr.'; END IF;
  IF (SELECT count(*) FROM public.guild_members m WHERE m.guild_id = p_guild) >= places THEN
    RAISE EXCEPTION 'Diese Gilde ist voll.';
  END IF;
  INSERT INTO public.guild_members (guild_id, user_id, role) VALUES (p_guild, p_person, 'member')
    ON CONFLICT (guild_id, user_id) DO NOTHING;
  DELETE FROM public.guild_requests WHERE guild_id = p_guild AND user_id = p_person;
  DELETE FROM public.guild_removals WHERE guild_id = p_guild AND user_id = p_person;
END $$;

-- Gives 'joined', or 'requested' for a guild that checks who comes in and for
-- somebody the lead has removed before.
CREATE OR REPLACE FUNCTION public.guild_join(p_guild uuid) RETURNS text
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE me uuid := public.guild_me('all'); g record;
BEGIN
  SELECT * INTO g FROM public.guilds WHERE id = p_guild FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'Diese Gilde gibt es nicht mehr.'; END IF;
  IF public.guild_role(p_guild, me) IS NOT NULL THEN RETURN 'joined'; END IF;
  IF COALESCE(g.is_public, true) AND NOT EXISTS (
      SELECT 1 FROM public.guild_removals x WHERE x.guild_id = p_guild AND x.user_id = me) THEN
    PERFORM public.guild_take_in(p_guild, me);
    RETURN 'joined';
  END IF;
  IF (SELECT count(*) FROM public.guild_members m WHERE m.guild_id = p_guild) >= COALESCE(g.max_members, 12) THEN
    RAISE EXCEPTION 'Diese Gilde ist voll.';
  END IF;
  INSERT INTO public.guild_requests (guild_id, user_id) VALUES (p_guild, me) ON CONFLICT DO NOTHING;
  IF FOUND THEN
    PERFORM public.guild_notice(g.leader_id, 'Anfrage für deine Gilde',
      (SELECT p.username FROM public.profiles p WHERE p.id = me) || ' möchte in „' || g.name || '“ mitmachen.', g.id);
  END IF;
  RETURN 'requested';
END $$;

-- Leaves the guild or takes back the own request. The trigger hands the lead
-- over; without members the guild is gone. Gives 'left' or 'dissolved'.
CREATE OR REPLACE FUNCTION public.guild_leave(p_guild uuid) RETURNS text
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE me uuid := public.guild_me(); was text; g record;
BEGIN
  IF me IS NULL THEN RAISE EXCEPTION 'Gib dir zuerst in deinem Profil einen Namen.'; END IF;
  PERFORM 1 FROM public.guilds WHERE id = p_guild FOR UPDATE;
  was := public.guild_role(p_guild, me);
  DELETE FROM public.guild_requests WHERE guild_id = p_guild AND user_id = me;
  DELETE FROM public.guild_members WHERE guild_id = p_guild AND user_id = me;
  SELECT * INTO g FROM public.guilds WHERE id = p_guild;
  IF NOT FOUND THEN RETURN 'dissolved'; END IF;
  IF was = 'leader' THEN
    PERFORM public.guild_notice(g.leader_id, 'Du leitest jetzt eine Gilde',
      'Die Leitung von „' || g.name || '“ ist an dich übergegangen.', g.id);
  END IF;
  RETURN 'left';
END $$;

CREATE OR REPLACE FUNCTION public.guild_answer(p_guild uuid, p_person uuid, p_yes boolean) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE me uuid := public.guild_me('all'); nam text;
BEGIN
  IF COALESCE(public.guild_role(p_guild, me), '') NOT IN ('leader', 'elder') THEN
    RAISE EXCEPTION 'Das darf nur die Leitung der Gilde.';
  END IF;
  SELECT name INTO nam FROM public.guilds WHERE id = p_guild FOR UPDATE;
  IF NOT EXISTS (SELECT 1 FROM public.guild_requests q WHERE q.guild_id = p_guild AND q.user_id = p_person) THEN
    RAISE EXCEPTION 'Diese Anfrage ist schon beantwortet.';
  END IF;
  IF p_yes IS TRUE THEN
    PERFORM public.guild_take_in(p_guild, p_person);
    PERFORM public.guild_notice(p_person, 'Du bist dabei', 'Du gehörst jetzt zur Gilde „' || nam || '“.', p_guild);
  ELSE
    DELETE FROM public.guild_requests WHERE guild_id = p_guild AND user_id = p_person;
    PERFORM public.guild_notice(p_person, 'Anfrage abgelehnt', 'Die Gilde „' || nam || '“ hat deine Anfrage abgelehnt.', p_guild);
  END IF;
END $$;

-- 'leader' hands the lead over: one statement changes both rows, so there is
-- always exactly one leader.
CREATE OR REPLACE FUNCTION public.guild_set_role(p_guild uuid, p_person uuid, p_role text) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE me uuid := public.guild_me('all'); nam text;
BEGIN
  SELECT name INTO nam FROM public.guilds WHERE id = p_guild FOR UPDATE;
  IF public.guild_role(p_guild, me) IS DISTINCT FROM 'leader' THEN
    RAISE EXCEPTION 'Das darf nur, wer die Gilde leitet.';
  END IF;
  IF p_person = me OR public.guild_role(p_guild, p_person) IS NULL THEN
    RAISE EXCEPTION 'Diese Person ist nicht mehr in der Gilde.';
  END IF;
  IF p_role = 'leader' THEN
    UPDATE public.guild_members SET role = CASE WHEN user_id = p_person THEN 'leader' ELSE 'elder' END
      WHERE guild_id = p_guild AND user_id IN (me, p_person);
    PERFORM public.guild_notice(p_person, 'Du leitest jetzt eine Gilde',
      'Die Leitung von „' || nam || '“ ist an dich übergegangen.', p_guild);
  ELSIF p_role IN ('elder', 'member') THEN
    UPDATE public.guild_members SET role = p_role WHERE guild_id = p_guild AND user_id = p_person;
  ELSE
    RAISE EXCEPTION 'Diese Aufgabe gibt es nicht.';
  END IF;
END $$;

CREATE OR REPLACE FUNCTION public.guild_remove_member(p_guild uuid, p_person uuid) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE me uuid := public.guild_me('all'); mine text; theirs text; nam text;
BEGIN
  SELECT name INTO nam FROM public.guilds WHERE id = p_guild FOR UPDATE;
  mine := public.guild_role(p_guild, me);
  theirs := public.guild_role(p_guild, p_person);
  IF theirs IS NULL THEN RETURN; END IF;
  IF p_person = me OR NOT COALESCE(mine = 'leader' OR (mine = 'elder' AND theirs = 'member'), false) THEN
    RAISE EXCEPTION 'Das darf nur, wer die Gilde leitet.';
  END IF;
  DELETE FROM public.guild_members WHERE guild_id = p_guild AND user_id = p_person;
  INSERT INTO public.guild_removals (guild_id, user_id) VALUES (p_guild, p_person) ON CONFLICT DO NOTHING;
  PERFORM public.guild_notice(p_person, 'Nicht mehr in der Gilde',
    'Die Leitung hat dich aus „' || nam || '“ entfernt.', p_guild);
END $$;

CREATE OR REPLACE FUNCTION public.guild_dissolve(p_guild uuid) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE me uuid := public.guild_me();
BEGIN
  IF me IS NULL OR public.guild_role(p_guild, me) IS DISTINCT FROM 'leader' THEN
    RAISE EXCEPTION 'Das darf nur, wer die Gilde leitet.';
  END IF;
  DELETE FROM public.guilds WHERE id = p_guild;
END $$;

-- ── 5. Tasks of a guild and their points ──────────────────────────────────
-- The server sets the points: five per day, at most 100.
CREATE OR REPLACE FUNCTION public.guild_task_create(
  p_guild uuid, p_title text, p_description text, p_type text, p_days integer, p_goal integer
) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  me uuid := public.guild_me('chat');
  today date := public.berlin_today();
  tit text := regexp_replace(trim(COALESCE(p_title, '')), '\s+', ' ', 'g');
  des text := trim(COALESCE(p_description, ''));
  new_id uuid;
BEGIN
  PERFORM 1 FROM public.guilds WHERE id = p_guild FOR UPDATE;
  IF COALESCE(public.guild_role(p_guild, me), '') NOT IN ('leader', 'elder') THEN
    RAISE EXCEPTION 'Das darf nur die Leitung der Gilde.';
  END IF;
  IF length(tit) < 3 OR length(tit) > 60 THEN RAISE EXCEPTION 'Der Titel braucht 3 bis 60 Zeichen.'; END IF;
  IF length(des) > 300 THEN RAISE EXCEPTION 'Die Beschreibung darf höchstens 300 Zeichen lang sein.'; END IF;
  IF COALESCE(p_type, '') NOT IN ('silence', 'manifestation', 'quiz', 'shadow', 'frequency', 'remote_viewing') THEN
    RAISE EXCEPTION 'Bitte wähle eine Art.';
  END IF;
  IF p_days IS NULL OR p_days < 3 OR p_days > 30 THEN RAISE EXCEPTION 'Eine Aufgabe läuft 3 bis 30 Tage.'; END IF;
  IF p_goal IS NULL OR p_goal < 1 OR p_goal > 1000 THEN RAISE EXCEPTION 'Das Ziel liegt zwischen 1 und 1000.'; END IF;
  IF (SELECT count(*) FROM public.guild_challenges t WHERE t.guild_id = p_guild AND t.end_date >= today) >= 3 THEN
    RAISE EXCEPTION 'Es laufen schon drei Aufgaben. Warte, bis eine endet.';
  END IF;
  INSERT INTO public.guild_challenges (guild_id, title, description, challenge_type, duration_days, start_date, end_date, goal_value, reward_xp)
    VALUES (p_guild, tit, des, p_type, p_days, today, today + (p_days - 1), p_goal, LEAST(p_days * 5, 100))
    RETURNING id INTO new_id;
  RETURN new_id;
END $$;

CREATE OR REPLACE FUNCTION public.guild_task_remove(p_task uuid) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE me uuid := public.guild_me('all'); g uuid;
BEGIN
  SELECT guild_id INTO g FROM public.guild_challenges WHERE id = p_task;
  IF g IS NULL THEN RETURN; END IF;
  IF COALESCE(public.guild_role(g, me), '') NOT IN ('leader', 'elder') THEN
    RAISE EXCEPTION 'Das darf nur die Leitung der Gilde.';
  END IF;
  DELETE FROM public.guild_challenges WHERE id = p_task;
END $$;

-- Stores how far the caller is. Reaching the goal pays the points once per
-- person and task, for at most two tasks in seven days, and only as far as the
-- daily limit of 300 is not used up yet.
CREATE OR REPLACE FUNCTION public.guild_task_report(p_task uuid, p_value integer) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  me uuid := public.guild_me('all');
  today date := public.berlin_today();
  t record;
  goal integer;
  val integer;
  was boolean;
  worth integer := 0;
BEGIN
  SELECT c.*, g.world AS in_world INTO t FROM public.guild_challenges c
    JOIN public.guilds g ON g.id = c.guild_id WHERE c.id = p_task;
  IF NOT FOUND THEN RAISE EXCEPTION 'Diese Aufgabe gibt es nicht mehr.'; END IF;
  IF public.guild_role(t.guild_id, me) IS NULL THEN
    RAISE EXCEPTION 'Tritt der Gilde bei, um mitzumachen.';
  END IF;
  IF today < t.start_date OR today > t.end_date THEN RAISE EXCEPTION 'Diese Aufgabe läuft nicht mehr.'; END IF;
  goal := GREATEST(COALESCE(t.goal_value, 1), 1);
  val := LEAST(GREATEST(COALESCE(p_value, 0), 0), goal);
  -- One report of a person at a time; the second waits here.
  PERFORM 1 FROM public.profiles WHERE id = me FOR UPDATE;
  SELECT completed INTO was FROM public.guild_challenge_progress WHERE challenge_id = p_task AND user_id = me;
  IF was IS TRUE THEN
    RETURN jsonb_build_object('value', goal, 'done', true, 'points', 0);
  END IF;
  INSERT INTO public.guild_challenge_progress AS c (challenge_id, user_id, current_value, completed, completed_at)
    VALUES (p_task, me, val, val >= goal, CASE WHEN val >= goal THEN now() END)
    ON CONFLICT (challenge_id, user_id) DO UPDATE SET current_value = EXCLUDED.current_value,
      completed = EXCLUDED.completed, completed_at = EXCLUDED.completed_at;
  IF val < goal THEN RETURN jsonb_build_object('value', val, 'done', false, 'points', 0); END IF;

  IF (SELECT count(*) FROM public.point_events e WHERE e.profile_id = me AND e.key LIKE 'guild:%'
        AND COALESCE(e.counted_on, e.day) > today - 7) < 2 THEN
    worth := LEAST(COALESCE(t.reward_xp, 0), 100,
      300 - COALESCE((SELECT sum(e.points) FROM public.point_events e WHERE e.profile_id = me
        AND COALESCE(e.counted_on, e.day) = today
        AND (e.key LIKE 'activity:%' OR e.key LIKE 'once:%' OR e.key LIKE 'guild:%')), 0));
  END IF;
  IF worth > 0 THEN
    INSERT INTO public.point_events (profile_id, key, day, points, world, counted_on)
      VALUES (me, 'guild:gilde_' || p_task, today, worth,
        CASE WHEN t.in_world IN ('materie', 'energie', 'vorhang', 'ursprung') THEN t.in_world END, today)
      ON CONFLICT DO NOTHING;
    IF FOUND THEN
      PERFORM set_config('wb.carried_over', 'off', true);
      UPDATE public.profiles SET xp = COALESCE(xp, 0) + worth WHERE id = me;
    ELSE
      worth := 0;
    END IF;
  END IF;
  RETURN jsonb_build_object('value', goal, 'done', true, 'points', GREATEST(worth, 0));
END $$;

-- ── 6. Rights ─────────────────────────────────────────────────────────────
REVOKE ALL ON FUNCTION public.guild_me(text), public.guild_role(uuid, uuid),
  public.guild_notice(uuid, text, text, uuid), public.guild_texts_ok(text, text, integer, text, text),
  public.guild_take_in(uuid, uuid) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.guild_list(text), public.guild_page(uuid),
  public.guild_create(text, text, text, integer, boolean, text, text),
  public.guild_edit(uuid, text, text, integer, boolean, text, text),
  public.guild_join(uuid), public.guild_leave(uuid), public.guild_answer(uuid, uuid, boolean),
  public.guild_set_role(uuid, uuid, text), public.guild_remove_member(uuid, uuid), public.guild_dissolve(uuid),
  public.guild_task_create(uuid, text, text, text, integer, integer), public.guild_task_remove(uuid),
  public.guild_task_report(uuid, integer) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.guild_list(text), public.guild_page(uuid),
  public.guild_create(text, text, text, integer, boolean, text, text),
  public.guild_edit(uuid, text, text, integer, boolean, text, text),
  public.guild_join(uuid), public.guild_leave(uuid), public.guild_answer(uuid, uuid, boolean),
  public.guild_set_role(uuid, uuid, text), public.guild_remove_member(uuid, uuid), public.guild_dissolve(uuid),
  public.guild_task_create(uuid, text, text, text, integer, integer), public.guild_task_remove(uuid),
  public.guild_task_report(uuid, integer) TO authenticated;
