-- Guilds (v226): founding, joining, leading, leaving, tasks with points, and
-- no way around the functions. Runs in GitHub Actions against an empty test
-- database.
\set ON_ERROR_STOP on
SET client_encoding = 'UTF8';
DO $$ BEGIN CREATE ROLE anon; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE ROLE authenticated; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE ROLE service_role; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
CREATE PUBLICATION supabase_realtime;
CREATE SCHEMA auth;
GRANT USAGE ON SCHEMA auth TO anon, authenticated;
GRANT USAGE ON SCHEMA public TO anon, authenticated, service_role;
CREATE FUNCTION auth.uid() RETURNS uuid LANGUAGE sql STABLE AS
  $$ SELECT NULLIF(current_setting('test.uid', true), '')::uuid $$;
CREATE TABLE auth.users (id uuid PRIMARY KEY);
CREATE TABLE profiles (id uuid PRIMARY KEY, username text, auth_uid uuid, avatar_url text, role text,
  xp integer NOT NULL DEFAULT 0, is_banned boolean, shadow_banned boolean);
CREATE TABLE followers (follower_id uuid, following_id uuid);
CREATE TABLE user_restrictions (user_id text NOT NULL, username text, scope text NOT NULL,
  is_permanent boolean NOT NULL DEFAULT false, expires_at timestamptz);
CREATE TABLE notices (who uuid, title text, data jsonb);

-- Stand-ins for functions of other migrations.
CREATE FUNCTION berlin_today() RETURNS date LANGUAGE sql STABLE AS
  $$ SELECT (now() AT TIME ZONE 'Europe/Berlin')::date $$;
CREATE FUNCTION chat_moderator() RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER AS $$
  SELECT EXISTS (SELECT 1 FROM public.profiles p
    WHERE (p.id = auth.uid() OR p.auth_uid = auth.uid()) AND p.role = 'moderator') $$;
CREATE FUNCTION reserved_name(p_name text) RETURNS boolean LANGUAGE sql IMMUTABLE AS
  $$ SELECT lower(p_name) LIKE '%weltenbibliothek%' $$;
CREATE FUNCTION fn_insert_notification_both(p_user_id uuid, p_type text, p_title text, p_body text, p_data jsonb)
RETURNS void LANGUAGE sql SECURITY DEFINER AS
  $$ INSERT INTO public.notices VALUES (p_user_id, p_title, p_data) $$;

\ir ../migrations/20261208_v148_points.sql
ALTER TABLE point_events ADD COLUMN world text, ADD COLUMN counted_on date;
\ir ../migrations/20260516_v65_avatar_guild_system.sql
\ir ../migrations/20261220_v216_area_blocks.sql

-- Anna signs in with the account f1 bound to her older profile a1.
INSERT INTO profiles (id, username, auth_uid, role) VALUES
  ('00000000-0000-0000-0000-0000000000a1', 'Anna', '00000000-0000-0000-0000-0000000000f1', NULL),
  ('00000000-0000-0000-0000-0000000000b2', 'Ben', NULL, NULL),
  ('00000000-0000-0000-0000-0000000000c3', 'Clara', NULL, NULL),
  ('00000000-0000-0000-0000-0000000000d4', 'Dirk', NULL, NULL),
  ('00000000-0000-0000-0000-0000000000e5', 'Emil', NULL, NULL),
  ('00000000-0000-0000-0000-000000000066', 'user_0123456789', NULL, NULL),
  ('00000000-0000-0000-0000-000000000077', 'Mona', NULL, 'moderator');
INSERT INTO auth.users SELECT id FROM profiles;
INSERT INTO auth.users VALUES
  ('00000000-0000-0000-0000-0000000000f1'), ('00000000-0000-0000-0000-0000000000b9');

-- ── Rows from before ──────────────────────────────────────────────────────
INSERT INTO guilds (id, name, description, world, leader_id, member_count) VALUES
  ('00000000-0000-0000-0001-000000000001', 'Alte Runde', 'x', 'materie', '00000000-0000-0000-0000-0000000000f1', 9),
  ('00000000-0000-0000-0001-000000000002', 'Doppelt', 'x', 'materie', '00000000-0000-0000-0000-0000000000f1', 9),
  ('00000000-0000-0000-0001-000000000003', 'Verwaist', 'x', 'materie', '00000000-0000-0000-0000-0000000000b9', 9),
  ('00000000-0000-0000-0001-000000000004', 'Leer', 'x', 'materie', '00000000-0000-0000-0000-0000000000b9', 9);
INSERT INTO guild_members (guild_id, user_id, role) VALUES
  -- the founder is missing, somebody else claims to lead
  ('00000000-0000-0000-0001-000000000001', '00000000-0000-0000-0000-0000000000b2', 'leader'),
  -- the same person with the sign-in and with the profile
  ('00000000-0000-0000-0001-000000000002', '00000000-0000-0000-0000-0000000000f1', 'leader'),
  ('00000000-0000-0000-0001-000000000002', '00000000-0000-0000-0000-0000000000a1', 'member'),
  ('00000000-0000-0000-0001-000000000003', '00000000-0000-0000-0000-0000000000c3', 'member');
INSERT INTO guild_challenges (id, guild_id, title, description, challenge_type, start_date, end_date, goal_value)
  VALUES ('00000000-0000-0000-0002-000000000001', '00000000-0000-0000-0001-000000000001', 'Alt', 'x', 'quiz',
    berlin_today() - 30, berlin_today() - 20, 3);
INSERT INTO guild_challenge_progress (challenge_id, user_id, current_value) VALUES
  ('00000000-0000-0000-0002-000000000001', '00000000-0000-0000-0000-0000000000f1', 2);

\ir ../migrations/20261220_v226_gilden.sql
-- Every push runs the old files again as well.
\ir ../migrations/20260516_v65_avatar_guild_system.sql
\ir ../migrations/20261220_v226_gilden.sql

-- ── Helpers ───────────────────────────────────────────────────────────────
CREATE FUNCTION gid(p_name text) RETURNS uuid LANGUAGE sql STABLE SECURITY DEFINER AS
  $$ SELECT id FROM public.guilds WHERE name = p_name $$;
CREATE FUNCTION task_named(p_title text) RETURNS uuid LANGUAGE sql STABLE SECURITY DEFINER AS
  $$ SELECT id FROM public.guild_challenges WHERE title = p_title $$;
-- 'Anna leader, Ben member'; a wrong count or leader in the guild row shows.
CREATE FUNCTION crew(p_name text) RETURNS text LANGUAGE sql STABLE SECURITY DEFINER AS $$
  SELECT string_agg(p.username || ' ' || m.role, ', ' ORDER BY p.username)
      || CASE WHEN g.member_count = count(*) THEN '' ELSE ' (wrong count)' END
      || CASE WHEN g.leader_id = (SELECT l.user_id FROM public.guild_members l
                WHERE l.guild_id = g.id AND l.role = 'leader') THEN '' ELSE ' (wrong leader)' END
  FROM public.guilds g JOIN public.guild_members m ON m.guild_id = g.id
  JOIN public.profiles p ON p.id = m.user_id
  WHERE g.name = p_name GROUP BY g.id $$;
-- true when the call was refused with a message that contains p_why
CREATE FUNCTION refused(q text, p_why text) RETURNS boolean LANGUAGE plpgsql AS $$
BEGIN
  EXECUTE q;
  RETURN false;
EXCEPTION WHEN others THEN
  IF strpos(SQLERRM, p_why) > 0 THEN RETURN true; END IF;
  RAISE NOTICE 'other reason: %', SQLERRM;
  RETURN false;
END $$;

DO $$ BEGIN
  ASSERT crew('Alte Runde') = 'Anna leader, Ben member', 'founder leads, claim ends';
  ASSERT crew('Doppelt') = 'Anna leader', 'one row per person';
  ASSERT crew('Verwaist') = 'Clara leader', 'next one leads';
  ASSERT gid('Leer') IS NULL, 'guild without people is gone';
  ASSERT (SELECT user_id FROM guild_challenge_progress) = '00000000-0000-0000-0000-0000000000a1', 'progress moved';
END $$;

-- ── Founding ──────────────────────────────────────────────────────────────
SET ROLE authenticated;
SET test.uid = '';
DO $$ BEGIN
  ASSERT refused($q$SELECT guild_create('Ohne Anmeldung', '', 'energie', 5, true, 'star', '#C9A24B')$q$, 'melde dich'), 'signed out';
END $$;
SET test.uid = '00000000-0000-0000-0000-000000000066';
DO $$ BEGIN
  ASSERT refused($q$SELECT guild_create('Ohne Namen', '', 'energie', 5, true, 'star', '#C9A24B')$q$, 'einen Namen'), 'no name yet';
  ASSERT refused($q$SELECT guild_join(gid('Alte Runde'))$q$, 'einen Namen'), 'no name, no join';
END $$;
SET test.uid = '00000000-0000-0000-0000-0000000000b2';
SELECT guild_create('  Nacht   Wache ', 'Himmel', 'ursprung', 3, true, 'star', '#C9A24B');
SELECT guild_create('Kräuterkreis', '', 'ursprung', 10, false, 'eco', '#8FAF7A');
SELECT guild_create('Steine', '', 'energie', 10, true, 'diamond', '#B89478');
DO $$ BEGIN
  ASSERT crew('Nacht Wache') = 'Ben leader', 'founder is in and leads';
  ASSERT refused($q$SELECT guild_create('Vierte', '', 'energie', 5, true, 'star', '#C9A24B')$q$, 'schon drei'), 'three at most';
END $$;
SELECT guild_dissolve(gid('Steine'));
DO $$ BEGIN
  ASSERT gid('Steine') IS NULL, 'dissolved';
  ASSERT refused($q$SELECT guild_create('nacht wache', '', 'energie', 5, true, 'star', '#C9A24B')$q$, 'gibt es schon'), 'name taken';
  ASSERT refused($q$SELECT guild_create('Team Weltenbibliothek', '', 'energie', 5, true, 'star', '#C9A24B')$q$, 'reserviert'), 'reserved name';
  ASSERT refused($q$SELECT guild_create('ab', '', 'energie', 5, true, 'star', '#C9A24B')$q$, '3 bis 40'), 'short name';
  ASSERT refused($q$SELECT guild_create('Riesig', '', 'energie', 51, true, 'star', '#C9A24B')$q$, '2 bis 50'), 'too many places';
  ASSERT refused($q$SELECT guild_create('Nirgends', '', 'mars', 5, true, 'star', '#C9A24B')$q$, 'eine Welt'), 'unknown world';
END $$;

-- ── Joining an open guild ─────────────────────────────────────────────────
SET test.uid = '00000000-0000-0000-0000-0000000000f1';
DO $$ BEGIN
  ASSERT guild_join(gid('Nacht Wache')) = 'joined', 'open guild';
  ASSERT guild_join(gid('Nacht Wache')) = 'joined', 'twice does no harm';
  ASSERT crew('Nacht Wache') = 'Anna member, Ben leader', 'under her profile';
  ASSERT (SELECT count(*) FROM jsonb_array_elements(guild_list()) e WHERE e ->> 'my_role' IS NOT NULL) = 3, 'own guilds in the list';
  ASSERT jsonb_array_length(guild_list('ursprung')) = 2, 'one world only';
END $$;
SET test.uid = '00000000-0000-0000-0000-0000000000c3';
SELECT guild_join(gid('Nacht Wache'));
SET test.uid = '00000000-0000-0000-0000-0000000000d4';
DO $$ BEGIN
  ASSERT refused($q$SELECT guild_join(gid('Nacht Wache'))$q$, 'voll'), 'full';
  ASSERT refused($q$SELECT guild_join('00000000-0000-0000-0000-000000000000')$q$, 'nicht mehr'), 'unknown guild';
END $$;
SET test.uid = '00000000-0000-0000-0000-0000000000b2';
DO $$ BEGIN
  ASSERT refused($q$SELECT guild_edit(gid('Nacht Wache'), 'Nacht Wache', '', 2, true, 'star', '#C9A24B')$q$, 'schon mehr'), 'not below the people in it';
END $$;

-- ── Nobody takes the lead ─────────────────────────────────────────────────
SET test.uid = '00000000-0000-0000-0000-0000000000f1';
DO $$ BEGIN
  ASSERT refused($q$SELECT guild_set_role(gid('Nacht Wache'), '00000000-0000-0000-0000-0000000000a1', 'leader')$q$, 'leitet'), 'not by function';
  ASSERT refused($q$SELECT guild_edit(gid('Nacht Wache'), 'Meins', '', 5, true, 'star', '#C9A24B')$q$, 'leitet'), 'no edit';
  ASSERT refused($q$SELECT guild_dissolve(gid('Nacht Wache'))$q$, 'leitet'), 'no end';
  ASSERT refused($q$SELECT guild_remove_member(gid('Nacht Wache'), '00000000-0000-0000-0000-0000000000b2')$q$, 'leitet'), 'no removal';
  ASSERT refused($q$UPDATE guild_members SET role = 'leader'$q$, 'permission denied'), 'not by table';
  ASSERT refused($q$INSERT INTO guild_members (guild_id, user_id, role) VALUES (gid('Kräuterkreis'), auth.uid(), 'leader')$q$, 'permission denied'), 'no own row';
END $$;
RESET ROLE;
-- Even while an older file has opened the table again.
GRANT SELECT, INSERT, UPDATE, DELETE ON guild_members TO authenticated;
CREATE POLICY test_open ON guild_members FOR ALL USING (true) WITH CHECK (true);
SET ROLE authenticated;
DO $$ BEGIN
  ASSERT refused($q$UPDATE guild_members SET role = 'leader'$q$, 'Gilden-Seite'), 'trigger holds';
  ASSERT refused($q$DELETE FROM guild_members$q$, 'Gilden-Seite'), 'trigger holds for delete';
END $$;
RESET ROLE;
DROP POLICY test_open ON guild_members;
REVOKE ALL ON guild_members FROM authenticated;

-- ── Closed guild ──────────────────────────────────────────────────────────
SET ROLE authenticated;
SET test.uid = '00000000-0000-0000-0000-0000000000f1';
DO $$ BEGIN
  ASSERT guild_join(gid('Kräuterkreis')) = 'requested', 'closed guild asks first';
  ASSERT crew('Kräuterkreis') = 'Ben leader', 'not in yet';
  ASSERT guild_page(gid('Kräuterkreis')) -> 'people' = 'null', 'outsiders do not see who is in';
  ASSERT guild_page(gid('Kräuterkreis')) -> 'requests' = '[]', 'nor who asked';
  ASSERT refused($q$SELECT guild_answer(gid('Kräuterkreis'), '00000000-0000-0000-0000-0000000000a1', true)$q$, 'Leitung'), 'no own yes';
END $$;
SET test.uid = '00000000-0000-0000-0000-0000000000d4';
SELECT guild_join(gid('Kräuterkreis'));
SET test.uid = '00000000-0000-0000-0000-0000000000e5';
SELECT guild_join(gid('Kräuterkreis'));
-- The team blocks both while their requests wait: Emil by his profile, Anna
-- by the sign-in bound to hers.
RESET ROLE;
INSERT INTO user_restrictions VALUES
  ('00000000-0000-0000-0000-0000000000e5', NULL, 'all', true, NULL),
  ('00000000-0000-0000-0000-0000000000f1', NULL, 'all', true, NULL);
SET ROLE authenticated;
SET test.uid = '00000000-0000-0000-0000-0000000000b2';
DO $$ BEGIN
  ASSERT jsonb_array_length(guild_page(gid('Kräuterkreis')) -> 'requests') = 3, 'lead sees all';
  ASSERT refused($q$SELECT guild_answer(gid('Kräuterkreis'), '00000000-0000-0000-0000-0000000000e5', true)$q$, 'gesperrt'), 'blocked profile stays out';
  ASSERT refused($q$SELECT guild_answer(gid('Kräuterkreis'), '00000000-0000-0000-0000-0000000000a1', true)$q$, 'gesperrt'), 'blocked sign-in stays out';
  ASSERT crew('Kräuterkreis') = 'Ben leader', 'nobody slipped in';
  PERFORM guild_answer(gid('Kräuterkreis'), '00000000-0000-0000-0000-0000000000e5', false);
END $$;
RESET ROLE;
DELETE FROM user_restrictions;
INSERT INTO user_restrictions VALUES ('legacy', 'Anna', 'all', true, NULL);
SET ROLE authenticated;
DO $$ BEGIN
  ASSERT refused($q$SELECT guild_answer(gid('Kräuterkreis'), '00000000-0000-0000-0000-0000000000a1', true)$q$, 'gesperrt'), 'blocked name stays out';
END $$;
RESET ROLE;
DELETE FROM user_restrictions;
SET ROLE authenticated;
DO $$ BEGIN
  PERFORM guild_answer(gid('Kräuterkreis'), '00000000-0000-0000-0000-0000000000a1', true);
  PERFORM guild_answer(gid('Kräuterkreis'), '00000000-0000-0000-0000-0000000000d4', false);
  ASSERT crew('Kräuterkreis') = 'Anna member, Ben leader', 'one in, one not';
  ASSERT refused($q$SELECT guild_answer(gid('Kräuterkreis'), '00000000-0000-0000-0000-0000000000d4', true)$q$, 'schon beantwortet'), 'answered once';
  -- Handing over: always exactly one leader.
  PERFORM guild_set_role(gid('Kräuterkreis'), '00000000-0000-0000-0000-0000000000a1', 'leader');
  ASSERT crew('Kräuterkreis') = 'Anna leader, Ben elder', 'handed over';
END $$;
RESET ROLE;
DO $$ BEGIN
  ASSERT (SELECT array_agg(title ORDER BY title) FROM notices WHERE who = '00000000-0000-0000-0000-0000000000a1')
    = ARRAY['Du bist dabei', 'Du leitest jetzt eine Gilde'], 'Anna was told';
  ASSERT EXISTS (SELECT 1 FROM notices WHERE who = '00000000-0000-0000-0000-0000000000d4' AND title = 'Anfrage abgelehnt'), 'Dirk was told';
END $$;

-- ── The lead leaves ───────────────────────────────────────────────────────
SET ROLE authenticated;
SELECT guild_set_role(gid('Nacht Wache'), '00000000-0000-0000-0000-0000000000c3', 'elder');
DO $$ BEGIN
  ASSERT guild_leave(gid('Nacht Wache')) = 'left', 'lead may go';
  ASSERT crew('Nacht Wache') = 'Anna member, Clara leader', 'deputy first';
END $$;
SET test.uid = '00000000-0000-0000-0000-0000000000d4';
SELECT guild_join(gid('Nacht Wache'));
SET test.uid = '00000000-0000-0000-0000-0000000000c3';
SELECT guild_leave(gid('Nacht Wache'));
DO $$ BEGIN
  ASSERT crew('Nacht Wache') = 'Anna leader, Dirk member', 'then the longest member';
END $$;
SET test.uid = '00000000-0000-0000-0000-0000000000f1';
SELECT guild_leave(gid('Nacht Wache'));
SET test.uid = '00000000-0000-0000-0000-0000000000d4';
DO $$ BEGIN
  ASSERT guild_leave(gid('Nacht Wache')) = 'dissolved', 'last one';
  ASSERT gid('Nacht Wache') IS NULL, 'guild is gone';
END $$;

-- ── Removed and blocked people ────────────────────────────────────────────
SELECT guild_create('Offene Runde', '', 'energie', 10, true, 'star', '#C9A24B');
SET test.uid = '00000000-0000-0000-0000-0000000000c3';
SELECT guild_join(gid('Offene Runde'));
SET test.uid = '00000000-0000-0000-0000-0000000000d4';
SELECT guild_remove_member(gid('Offene Runde'), '00000000-0000-0000-0000-0000000000c3');
SET test.uid = '00000000-0000-0000-0000-0000000000c3';
DO $$ BEGIN
  ASSERT guild_join(gid('Offene Runde')) = 'requested', 'removed: only with consent';
  ASSERT crew('Offene Runde') = 'Dirk leader', 'not back by herself';
END $$;
SET test.uid = '00000000-0000-0000-0000-0000000000d4';
SELECT guild_answer(gid('Offene Runde'), '00000000-0000-0000-0000-0000000000c3', true);
SET test.uid = '00000000-0000-0000-0000-0000000000c3';
DO $$ BEGIN
  ASSERT crew('Offene Runde') = 'Clara member, Dirk leader', 'back with consent';
  PERFORM guild_leave(gid('Offene Runde'));
  ASSERT guild_join(gid('Offene Runde')) = 'joined', 'forgiven for good';
END $$;
RESET ROLE;
INSERT INTO user_restrictions VALUES
  ('00000000-0000-0000-0000-0000000000e5', 'Emil', 'all', true, NULL),
  ('00000000-0000-0000-0000-0000000000a1', 'Anna', 'chat', false, now() + interval '1 hour'),
  ('00000000-0000-0000-0000-0000000000c3', 'Clara', 'all', false, now() - interval '1 hour');
SET ROLE authenticated;
SET test.uid = '00000000-0000-0000-0000-0000000000e5';
DO $$ BEGIN
  ASSERT refused($q$SELECT guild_join(gid('Offene Runde'))$q$, 'gesperrt'), 'blocked: no join';
  ASSERT refused($q$SELECT guild_create('Emils Runde', '', 'energie', 5, true, 'star', '#C9A24B')$q$, 'gesperrt'), 'blocked: no founding';
END $$;
SET test.uid = '00000000-0000-0000-0000-0000000000f1';
DO $$ BEGIN
  ASSERT refused($q$SELECT guild_edit(gid('Kräuterkreis'), 'Neuer Text', '', 10, false, 'eco', '#8FAF7A')$q$, 'gesperrt'), 'chat block: no texts for all';
END $$;

-- ── Tasks and points ──────────────────────────────────────────────────────
SET test.uid = '00000000-0000-0000-0000-0000000000d4';
SELECT guild_task_create(gid('Offene Runde'), 'Kurz', '', 'silence', 3, 2);
SELECT guild_task_create(gid('Offene Runde'), 'Lang', '', 'quiz', 30, 1);
SELECT guild_task_create(gid('Offene Runde'), 'Mittel', '', 'shadow', 5, 1);
DO $$ BEGIN
  ASSERT refused($q$SELECT guild_task_create(gid('Offene Runde'), 'Vierte', '', 'quiz', 5, 1)$q$, 'schon drei'), 'three tasks at most';
END $$;
SET test.uid = '00000000-0000-0000-0000-0000000000c3';
DO $$ BEGIN
  ASSERT refused($q$SELECT guild_task_create(gid('Offene Runde'), 'Meine', '', 'quiz', 5, 1)$q$, 'Leitung'), 'only the lead writes tasks';
  ASSERT guild_task_report(task_named('Kurz'), 1) = '{"value":1,"done":false,"points":0}', 'on the way';
  ASSERT guild_task_report(task_named('Kurz'), 99) = '{"value":2,"done":true,"points":15}', 'goal: five per day';
  ASSERT guild_task_report(task_named('Kurz'), 2) = '{"value":2,"done":true,"points":0}', 'only once';
  PERFORM guild_task_report(task_named('Kurz'), 0);
  ASSERT guild_task_report(task_named('Kurz'), 2) ->> 'points' = '0', 'going back does not pay again';
  ASSERT guild_task_report(task_named('Lang'), 1) ->> 'points' = '100', 'at most 100';
  ASSERT guild_task_report(task_named('Mittel'), 1) = '{"value":1,"done":true,"points":0}', 'two paid tasks a week';
END $$;
SET test.uid = '00000000-0000-0000-0000-0000000000f1';
DO $$ BEGIN
  ASSERT refused($q$SELECT guild_task_report(task_named('Lang'), 1)$q$, 'Tritt der Gilde bei'), 'members only';
END $$;
RESET ROLE;
DO $$ BEGIN
  ASSERT (SELECT xp FROM profiles WHERE username = 'Clara') = 115, 'total of Clara';
  ASSERT (SELECT sum(points) FROM points_by_day WHERE profile_id = '00000000-0000-0000-0000-0000000000c3') = 115, 'counts for the week';
END $$;
-- Dirk has only ten points left for today.
INSERT INTO point_events (profile_id, key, day, points, counted_on)
  VALUES ('00000000-0000-0000-0000-0000000000d4', 'activity:test', berlin_today(), 290, berlin_today());
UPDATE guild_challenges SET start_date = berlin_today() - 9, end_date = berlin_today() - 1 WHERE title = 'Mittel';
SET ROLE authenticated;
SET test.uid = '00000000-0000-0000-0000-0000000000d4';
DO $$ BEGIN
  ASSERT guild_task_report(task_named('Lang'), 1) ->> 'points' = '10', 'daily limit';
  ASSERT refused($q$SELECT guild_task_report(task_named('Mittel'), 1)$q$, 'nicht mehr'), 'over is over';
  PERFORM guild_task_remove(task_named('Lang'));
END $$;
DO $$ BEGIN ASSERT task_named('Lang') IS NULL, 'task removed'; END $$;
RESET ROLE;
DO $$ BEGIN
  ASSERT (SELECT xp FROM profiles WHERE username = 'Dirk') = 10, 'points stay without the task';
END $$;

-- ── Rights ────────────────────────────────────────────────────────────────
DO $$ DECLARE t text; p text; f text; r text; BEGIN
  FOREACH r IN ARRAY ARRAY['anon', 'authenticated'] LOOP
    FOREACH t IN ARRAY ARRAY['guilds', 'guild_members', 'guild_challenges', 'guild_challenge_progress',
      'guild_requests', 'guild_removals'] LOOP
      FOREACH p IN ARRAY ARRAY['SELECT', 'INSERT', 'UPDATE', 'DELETE'] LOOP
        ASSERT NOT has_table_privilege(r, t, p), r || ' ' || p || ' ' || t;
      END LOOP;
    END LOOP;
    FOREACH f IN ARRAY ARRAY['guild_person(uuid)', 'guild_me(text)', 'guild_role(uuid,uuid)',
      'guild_notice(uuid,text,text,uuid)', 'guild_texts_ok(text,text,integer,text,text)',
      'guild_take_in(uuid,uuid)', 'guild_follow_members()'] LOOP
      ASSERT NOT has_function_privilege(r, f, 'EXECUTE'), r || ' ' || f;
    END LOOP;
  END LOOP;
  ASSERT NOT has_function_privilege('anon', 'guild_list(text)', 'EXECUTE'), 'guests have no list';
  ASSERT has_function_privilege('authenticated', 'guild_join(uuid)', 'EXECUTE'), 'members can join';
  ASSERT has_table_privilege('service_role', 'guilds', 'DELETE'), 'the team removes through the worker';
END $$;

-- ── Account deleted ───────────────────────────────────────────────────────
DELETE FROM profiles WHERE username = 'Dirk';
DO $$ BEGIN
  ASSERT crew('Offene Runde') = 'Clara leader', 'guild goes on';
END $$;
DELETE FROM profiles WHERE username = 'Clara';
DO $$ BEGIN
  ASSERT gid('Offene Runde') IS NULL, 'nobody left';
END $$;
SELECT 'guilds ok' AS result;
