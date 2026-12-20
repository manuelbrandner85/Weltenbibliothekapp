-- Server identity (v205): own chat messages, XP once, private profile fields.
-- Runs in GitHub Actions against an empty test database.
\set ON_ERROR_STOP on
DO $$ BEGIN CREATE ROLE anon; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE ROLE authenticated; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE ROLE service_role; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
CREATE SCHEMA auth;
GRANT USAGE ON SCHEMA auth TO anon, authenticated, service_role;
CREATE TABLE auth.users (id uuid PRIMARY KEY);
CREATE FUNCTION auth.uid() RETURNS uuid LANGUAGE sql STABLE AS
  $$ SELECT NULLIF(current_setting('test.uid', true), '')::uuid $$;
GRANT EXECUTE ON FUNCTION auth.uid() TO anon, authenticated, service_role;

-- Stand-ins for the production tables this migration touches.
CREATE TABLE public.profiles (
  id uuid PRIMARY KEY, username text, display_name text, avatar_url text, role text,
  xp integer NOT NULL DEFAULT 0, is_banned boolean DEFAULT false, shadow_banned boolean DEFAULT false,
  legacy_user_id text, full_name text, birth_date date, birth_place text, world text);
CREATE TABLE public.followers (follower_id uuid, following_id uuid);
CREATE TABLE public.chat_messages (
  id uuid PRIMARY KEY, room_id text, user_id uuid, username text, content text, message text,
  edited boolean DEFAULT false, is_edited boolean DEFAULT false, edited_at timestamptz,
  is_deleted boolean DEFAULT false, deleted_at timestamptz);
ALTER TABLE public.chat_messages ENABLE ROW LEVEL SECURITY;
CREATE POLICY chat_messages_select_all ON public.chat_messages FOR SELECT USING (true);
-- An old rule by name that must not survive.
CREATE POLICY chat_messages_update_own ON public.chat_messages FOR UPDATE USING (true);
CREATE POLICY prediction_votes_dummy_name ON public.chat_messages FOR DELETE USING (true);
CREATE TABLE public.prediction_votes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(), prediction_id text, user_id text, -- text as in production
  legacy_user_id text, vote smallint DEFAULT 1);
ALTER TABLE public.prediction_votes ENABLE ROW LEVEL SECURITY;
CREATE TABLE public.notification_queue (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(), user_id uuid, legacy_user_id text, title text);
ALTER TABLE public.notification_queue ENABLE ROW LEVEL SECURITY;
CREATE POLICY "notif_select_own_invisible" ON public.notification_queue FOR SELECT
  USING (auth.uid() = user_id OR (legacy_user_id IS NOT NULL AND legacy_user_id IN (
    SELECT legacy_user_id FROM public.profiles WHERE auth.uid() = id)));
CREATE POLICY prediction_votes_select_all ON public.prediction_votes FOR SELECT USING (true);
CREATE POLICY prediction_votes_insert_any ON public.prediction_votes FOR INSERT WITH CHECK (true);
CREATE POLICY prediction_votes_update_own ON public.prediction_votes FOR UPDATE USING (true) WITH CHECK (true);
CREATE TABLE public.user_achievements (user_id uuid, achievement_id text, UNIQUE (user_id, achievement_id));
CREATE TABLE public.notifications (user_id uuid, type text, title text, body text, data jsonb);
CREATE FUNCTION public.fn_insert_notification_both(p_user_id uuid, p_type text, p_title text,
  p_body text, p_data jsonb) RETURNS void LANGUAGE sql SECURITY DEFINER AS
  $$ INSERT INTO public.notifications VALUES (p_user_id, p_type, p_title, p_body, p_data) $$;
CREATE TABLE public.user_skill_tree (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(), user_id uuid NOT NULL, world text NOT NULL,
  skill_key text NOT NULL, level int NOT NULL DEFAULT 1 CHECK (level BETWEEN 1 AND 10),
  xp int NOT NULL DEFAULT 0 CHECK (xp >= 0), UNIQUE (user_id, world, skill_key));
CREATE TABLE public.user_vorhang_progress (user_id uuid, module_code text, completed_at timestamptz);
INSERT INTO public.user_vorhang_progress VALUES
  ('00000000-0000-0000-0000-0000000000a1', 'V-OLD', now());
CREATE TABLE public.account_requests (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(), type text NOT NULL, user_id text, username text,
  message text, status text NOT NULL DEFAULT 'pending', handled_by text,
  created_at timestamptz NOT NULL DEFAULT now(), handled_at timestamptz,
  CONSTRAINT account_requests_type_chk CHECK (type IN ('reactivation','appeal','self_deletion')));
ALTER TABLE public.account_requests ENABLE ROW LEVEL SECURITY;
-- Supabase gives the client roles everything on new tables.
GRANT ALL ON ALL TABLES IN SCHEMA public TO anon, authenticated, service_role;
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
CREATE POLICY profiles_read ON public.profiles FOR SELECT USING (true);
CREATE POLICY profiles_own ON public.profiles FOR UPDATE USING (id = auth.uid());

\ir ../migrations/20261208_v148_points.sql
\ir ../migrations/20261219_v190_points_per_world.sql
-- Every step runs twice, as on each release.
\ir ../migrations/20261219_v205_server_identity.sql
\ir ../migrations/20261219_v205_server_identity.sql
\ir ../migrations/20261219_v208_profile_link_requests.sql
\ir ../migrations/20261219_v208_profile_link_requests.sql
\ir ../migrations/20261220_v212_own_profile_order.sql
\ir ../migrations/20261220_v212_own_profile_order.sql

INSERT INTO public.profiles (id, username, role, full_name, birth_date, legacy_user_id) VALUES
  ('00000000-0000-0000-0000-0000000000a1', 'Anna', 'user', 'Anna Beispiel', '1990-01-02', NULL),
  ('00000000-0000-0000-0000-0000000000b2', 'Ben', 'user', 'Ben Beispiel', '1985-03-04', 'user_1700000000000_42'),
  ('00000000-0000-0000-0000-0000000000c3', 'Mod', 'moderator', NULL, NULL, NULL);
INSERT INTO public.chat_messages (id, room_id, user_id, username, content, message) VALUES
  ('00000000-0000-0000-0000-00000000e001', 'r', '00000000-0000-0000-0000-0000000000a1', 'Anna', 'hallo', 'hallo'),
  ('00000000-0000-0000-0000-00000000e002', 'r', '00000000-0000-0000-0000-0000000000b2', 'Ben', 'hi', 'hi');

DO $$
BEGIN
  ASSERT NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename = 'chat_messages'
    AND policyname = 'prediction_votes_dummy_name'), 'old delete rule removed';
  ASSERT (SELECT count(*) FROM pg_policies WHERE tablename = 'chat_messages'
    AND cmd IN ('UPDATE', 'DELETE')) = 4, 'four chat rules';
  ASSERT NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename = 'prediction_votes'
    AND policyname = 'prediction_votes_insert_any'), 'open vote rule removed';
  ASSERT NOT has_function_privilege('authenticated',
    'public.fn_insert_notification_both(uuid,text,text,text,jsonb)', 'EXECUTE'), 'helper closed';
  ASSERT NOT has_function_privilege('anon',
    'public.fn_insert_notification_both(uuid,text,text,text,jsonb)', 'EXECUTE'), 'helper closed for anon';
  ASSERT NOT has_function_privilege('anon', 'public.delete_chat_message(uuid,uuid)', 'EXECUTE'), 'delete rpc closed for anon';
  ASSERT NOT has_function_privilege('authenticated', 'public.add_skill_xp(uuid,text,text,integer)', 'EXECUTE'), 'skill xp server only';
  ASSERT EXISTS (SELECT 1 FROM public.module_xp_awards WHERE module_code = 'V-OLD'), 'old module counted';
  ASSERT public.berlin_today() = (now() AT TIME ZONE 'Europe/Berlin')::date, 'German day';
  ASSERT NOT public.caller_is_service(), 'no claims, no server';
  PERFORM set_config('request.jwt.claims', '{"role":"service_role"}', true);
  ASSERT public.caller_is_service(), 'claims JSON';
  PERFORM set_config('request.jwt.claims', 'kaputt', true);
  ASSERT NOT public.caller_is_service(), 'broken claims';
  RAISE NOTICE 'setup ok';
END $$;

-- ── Chat as Anna ──
SET ROLE authenticated;
SET test.uid = '00000000-0000-0000-0000-0000000000a1';
UPDATE public.chat_messages SET content = 'geaendert' WHERE id = '00000000-0000-0000-0000-00000000e001';
UPDATE public.chat_messages SET content = 'fremd' WHERE id = '00000000-0000-0000-0000-00000000e002';
DELETE FROM public.chat_messages WHERE id = '00000000-0000-0000-0000-00000000e002';
-- The parameter names Ben, the sign-in is Anna: nothing happens.
SELECT public.edit_chat_message('00000000-0000-0000-0000-00000000e002', 'rpc', '00000000-0000-0000-0000-0000000000b2');
SELECT public.delete_chat_message('00000000-0000-0000-0000-00000000e002', '00000000-0000-0000-0000-0000000000b2');
RESET ROLE;
DO $$
BEGIN
  ASSERT (SELECT content FROM public.chat_messages WHERE id = '00000000-0000-0000-0000-00000000e001') = 'geaendert', 'own edit';
  ASSERT (SELECT content FROM public.chat_messages WHERE id = '00000000-0000-0000-0000-00000000e002') = 'hi', 'no foreign edit';
  ASSERT NOT (SELECT is_deleted FROM public.chat_messages WHERE id = '00000000-0000-0000-0000-00000000e002'), 'no foreign delete';
END $$;

-- ── Direct writes: only as oneself, with the own name ──
SET ROLE authenticated;
SET test.uid = '00000000-0000-0000-0000-0000000000a1';
INSERT INTO public.chat_messages (id, room_id, user_id, username, content, message) VALUES
  ('00000000-0000-0000-0000-00000000e003', 'r', '00000000-0000-0000-0000-0000000000a1', 'Ben', 'x', 'x');
DO $$
BEGIN
  BEGIN
    INSERT INTO public.chat_messages (id, room_id, user_id, username, content, message) VALUES
      ('00000000-0000-0000-0000-00000000e004', 'r', '00000000-0000-0000-0000-0000000000b2', 'Ben', 'x', 'x');
    RAISE EXCEPTION 'writing as someone else should fail';
  EXCEPTION WHEN insufficient_privilege THEN NULL;
  END;
END $$;
RESET ROLE;
DO $$
BEGIN
  ASSERT (SELECT username FROM public.chat_messages WHERE id = '00000000-0000-0000-0000-00000000e003') = 'Anna', 'own name, not Ben';
END $$;
-- The server key writes as it likes (tool bot, worker).
INSERT INTO public.chat_messages (id, room_id, user_id, username, content, message) VALUES
  ('00000000-0000-0000-0000-00000000e005', 'r', NULL, '🤖 Tool-Bot', 'x', 'x');
DO $$
BEGIN
  ASSERT (SELECT username FROM public.chat_messages WHERE id = '00000000-0000-0000-0000-00000000e005') = '🤖 Tool-Bot', 'server name kept';
END $$;

-- ── An edit keeps the author; team names stay with the team ──
INSERT INTO public.profiles (id, username, role) VALUES
  ('00000000-0000-0000-0000-0000000000e5', 'W3lten Bib1iothek', 'user'),
  ('00000000-0000-0000-0000-0000000000f6', 'Weltenbibliothek', 'root_admin');
SET ROLE authenticated;
SET test.uid = '00000000-0000-0000-0000-0000000000a1';
UPDATE public.chat_messages
   SET username = 'Weltenbibliothek', user_id = '00000000-0000-0000-0000-0000000000b2', content = 'neu'
 WHERE id = '00000000-0000-0000-0000-00000000e003';
SET test.uid = '00000000-0000-0000-0000-0000000000e5';
INSERT INTO public.chat_messages (id, room_id, user_id, username, content, message) VALUES
  ('00000000-0000-0000-0000-00000000e007', 'r', '00000000-0000-0000-0000-0000000000e5', 'x', 'x', 'x');
SET test.uid = '00000000-0000-0000-0000-0000000000f6';
INSERT INTO public.chat_messages (id, room_id, user_id, username, content, message) VALUES
  ('00000000-0000-0000-0000-00000000e008', 'r', '00000000-0000-0000-0000-0000000000f6', 'x', 'x', 'x');
RESET ROLE;
DO $$
BEGIN
  ASSERT (SELECT username FROM public.chat_messages WHERE id = '00000000-0000-0000-0000-00000000e003') = 'Anna', 'edit keeps the name';
  ASSERT (SELECT user_id FROM public.chat_messages WHERE id = '00000000-0000-0000-0000-00000000e003') = '00000000-0000-0000-0000-0000000000a1', 'edit keeps the author';
  ASSERT (SELECT content FROM public.chat_messages WHERE id = '00000000-0000-0000-0000-00000000e003') = 'neu', 'edit changes the text';
  ASSERT (SELECT username FROM public.chat_messages WHERE id = '00000000-0000-0000-0000-00000000e007') = 'Mitglied', 'look-alike team name replaced';
  ASSERT (SELECT username FROM public.chat_messages WHERE id = '00000000-0000-0000-0000-00000000e008') = 'Weltenbibliothek', 'main account keeps its name';
  ASSERT public.reserved_name(U&'\0410dmin'), 'Cyrillic A';
  ASSERT public.reserved_name('Tool-Bot'), 'bot';
  ASSERT public.reserved_name('Moderator_Max'), 'moderator prefix';
  ASSERT NOT public.reserved_name('Robert'), 'Robert';
  ASSERT NOT public.reserved_name('Badminton'), 'Badminton';
  ASSERT NOT public.reserved_name('Mitglied'), 'Mitglied';
  ASSERT public.name_skeleton('Ölbär 7') = 'oibart', 'skeleton';
  ASSERT public.reserved_name(U&'\+01D400dmin'), 'bold A';
  ASSERT public.reserved_name(U&'Adm\0131n'), 'dotless i';
  ASSERT public.reserved_name(U&'\0102dmin'), 'A with breve';
  ASSERT public.reserved_name(U&'W\0435ltenbibliothek'), 'Cyrillic e';
  ASSERT NOT public.name_clean(U&'Anna \+01F600'), 'emoji is not foldable';
  ASSERT public.name_clean('Jürgen B.'), 'German name';
END $$;

-- ── Chat as moderator ──
SET ROLE authenticated;
SET test.uid = '00000000-0000-0000-0000-0000000000c3';
SELECT public.delete_chat_message('00000000-0000-0000-0000-00000000e002', NULL);
RESET ROLE;
DO $$
BEGIN
  ASSERT (SELECT is_deleted FROM public.chat_messages WHERE id = '00000000-0000-0000-0000-00000000e002'), 'moderator deletes';
END $$;

-- ── Anonymous may not change messages ──
SET ROLE anon;
SET test.uid = '';
DO $$
BEGIN
  BEGIN
    UPDATE public.chat_messages SET content = 'x';
    RAISE EXCEPTION 'anon update should fail';
  EXCEPTION WHEN insufficient_privilege THEN NULL;
  END;
  BEGIN
    INSERT INTO public.chat_messages (id, room_id, username, content, message) VALUES
      ('00000000-0000-0000-0000-00000000e006', 'r', 'Anna', 'x', 'x');
    RAISE EXCEPTION 'anon insert should fail';
  EXCEPTION WHEN insufficient_privilege THEN NULL;
  END;
END $$;
RESET ROLE;

-- ── Profiles: binding and private fields ──
SET ROLE authenticated;
SET test.uid = '00000000-0000-0000-0000-0000000000a1';
UPDATE public.profiles SET auth_uid = '00000000-0000-0000-0000-0000000000b2' WHERE id = '00000000-0000-0000-0000-0000000000a1';
DO $$
DECLARE me jsonb;
BEGIN
  ASSERT (SELECT username FROM public.profiles WHERE id = '00000000-0000-0000-0000-0000000000b2') = 'Ben', 'public name readable';
  BEGIN
    PERFORM full_name FROM public.profiles WHERE id = '00000000-0000-0000-0000-0000000000b2';
    RAISE EXCEPTION 'real name of others should be hidden';
  EXCEPTION WHEN insufficient_privilege THEN NULL;
  END;
  BEGIN
    PERFORM * FROM public.profiles;
    RAISE EXCEPTION 'select star should need the owner path';
  EXCEPTION WHEN insufficient_privilege THEN NULL;
  END;
  me := public.my_profile();
  ASSERT me ->> 'full_name' = 'Anna Beispiel', 'own real name via my_profile';
  ASSERT me ->> 'birth_date' = '1990-01-02', 'own birth date via my_profile';
END $$;
-- The owner can still change the own private fields.
UPDATE public.profiles SET birth_place = 'Wien' WHERE id = '00000000-0000-0000-0000-0000000000a1';
RESET ROLE;
DO $$
BEGIN
  ASSERT (SELECT auth_uid FROM public.profiles WHERE id = '00000000-0000-0000-0000-0000000000a1') IS NULL, 'client cannot bind';
  ASSERT (SELECT birth_place FROM public.profiles WHERE id = '00000000-0000-0000-0000-0000000000a1') = 'Wien', 'own update';
END $$;
-- The server binds Ben's old row to a new sign-in; my_profile finds it.
INSERT INTO auth.users VALUES ('00000000-0000-0000-0000-0000000000d4');
UPDATE public.profiles SET auth_uid = '00000000-0000-0000-0000-0000000000d4' WHERE id = '00000000-0000-0000-0000-0000000000b2';
SET ROLE authenticated;
SET test.uid = '00000000-0000-0000-0000-0000000000d4';
DO $$
BEGIN
  ASSERT public.my_profile() ->> 'username' = 'Ben', 'bound row';
END $$;
RESET ROLE;

-- ── Old device ids stay private, own old rows stay readable ──
INSERT INTO public.notification_queue (user_id, legacy_user_id, title) VALUES
  (NULL, 'user_1700000000000_42', 'fuer Ben'),
  (NULL, 'user_9_other', 'fremd');
SET ROLE authenticated;
SET test.uid = '00000000-0000-0000-0000-0000000000b2';
DO $$
BEGIN
  BEGIN
    PERFORM legacy_user_id FROM public.profiles;
    RAISE EXCEPTION 'old device ids should be hidden';
  EXCEPTION WHEN insufficient_privilege THEN NULL;
  END;
  BEGIN
    PERFORM auth_uid FROM public.profiles;
    RAISE EXCEPTION 'bound sign-ins should be hidden';
  EXCEPTION WHEN insufficient_privilege THEN NULL;
  END;
  ASSERT public.my_legacy_user_id() = 'user_1700000000000_42', 'own old id';
  ASSERT (SELECT count(*) FROM public.notification_queue) = 1, 'own old notifications only';
  ASSERT (SELECT title FROM public.notification_queue) = 'fuer Ben', 'the right one';
END $$;
RESET ROLE;

-- ── Votes and achievements ──
SET ROLE authenticated;
SET test.uid = '00000000-0000-0000-0000-0000000000a1';
INSERT INTO public.prediction_votes (prediction_id, user_id) VALUES ('p1', '00000000-0000-0000-0000-0000000000a1');
DO $$
BEGIN
  BEGIN
    INSERT INTO public.prediction_votes (prediction_id, user_id) VALUES ('p1', '00000000-0000-0000-0000-0000000000b2');
    RAISE EXCEPTION 'vote for someone else should fail';
  EXCEPTION WHEN insufficient_privilege THEN NULL;
  END;
  ASSERT public.fn_unlock_achievement('00000000-0000-0000-0000-0000000000a1', 'first_read', 'Leser', '📖'), 'own achievement';
  ASSERT NOT public.fn_unlock_achievement('00000000-0000-0000-0000-0000000000b2', 'first_read', 'Leser', '📖'), 'not for others';
  BEGIN
    PERFORM public.add_user_xp('00000000-0000-0000-0000-0000000000a1', 500, 'zu viel');
    RAISE EXCEPTION 'self xp over 100 should fail';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM LIKE 'self xp%' THEN RAISE; END IF;
  END;
  ASSERT (public.add_points('activity', 'daily_login', 10) ->> 'added') = '10', 'points still work';
END $$;
RESET ROLE;

-- ── Server key: XP once, skill XP adds up ──
SET ROLE service_role;
SET test.uid = '';
SELECT set_config('request.jwt.claims', '{"role":"service_role"}', false);
DO $$
DECLARE before integer;
BEGIN
  before := (SELECT xp FROM public.profiles WHERE id = '00000000-0000-0000-0000-0000000000b2');
  ASSERT public.award_module_xp_once('00000000-0000-0000-0000-0000000000d4',
    '00000000-0000-0000-0000-0000000000b2', 'vorhang', 'V1', 50) = 50, 'first award';
  ASSERT public.award_module_xp_once('00000000-0000-0000-0000-0000000000d4',
    '00000000-0000-0000-0000-0000000000b2', 'vorhang', 'V1', 50) = 0, 'second award is 0';
  ASSERT (SELECT xp FROM public.profiles WHERE id = '00000000-0000-0000-0000-0000000000b2') = before + 50, 'paid once';
  ASSERT public.award_module_xp_once('00000000-0000-0000-0000-0000000000a1',
    '00000000-0000-0000-0000-0000000000a1', 'vorhang', 'V-OLD', 50) = 0, 'finished before v205';
  PERFORM public.add_skill_xp('00000000-0000-0000-0000-0000000000a1', 'materie', 'recherche', 80);
  PERFORM public.add_skill_xp('00000000-0000-0000-0000-0000000000a1', 'materie', 'recherche', 5000);
  ASSERT (SELECT xp FROM public.user_skill_tree WHERE skill_key = 'recherche') = 180, 'adds up, capped per call';
  ASSERT public.add_user_xp('00000000-0000-0000-0000-0000000000a1', 300, 'server') > 300, 'server xp works';
END $$;
SELECT set_config('request.jwt.claims', '', false);
RESET ROLE;

-- Without the server key the server-only steps refuse.
SET ROLE authenticated;
SET test.uid = '00000000-0000-0000-0000-0000000000a1';
DO $$
BEGIN
  BEGIN
    PERFORM public.award_module_xp_once('00000000-0000-0000-0000-0000000000a1',
      '00000000-0000-0000-0000-0000000000a1', 'vorhang', 'V9', 50);
    RAISE EXCEPTION 'award should be server only';
  EXCEPTION WHEN insufficient_privilege THEN NULL;
  END;
  RAISE NOTICE 'identity ok';
END $$;
RESET ROLE;

-- v208: the team links an older profile row to a sign-in, with all checks.
INSERT INTO auth.users (id) VALUES
  ('00000000-0000-0000-0000-0000000008c2'), ('00000000-0000-0000-0000-0000000008c3'),
  ('00000000-0000-0000-0000-0000000008c5');
INSERT INTO public.profiles (id, username, role, legacy_user_id) VALUES
  ('00000000-0000-0000-0000-0000000008c1', 'Alt1', 'user', 'user_1_alt'),
  ('00000000-0000-0000-0000-0000000008c2', 'Neu', 'user', NULL),
  ('00000000-0000-0000-0000-0000000008c4', 'Alt2', 'user', 'user_2_alt');
SET ROLE authenticated;
DO $$
BEGIN
  BEGIN
    PERFORM public.link_profile_auth_uid('00000000-0000-0000-0000-0000000008c1',
      '00000000-0000-0000-0000-0000000008c3');
    RAISE EXCEPTION 'linking should be server only';
  EXCEPTION WHEN insufficient_privilege THEN NULL;
  END;
END $$;
RESET ROLE;
DO $$
DECLARE
  l1 uuid := '00000000-0000-0000-0000-0000000008c1';
  l2 uuid := '00000000-0000-0000-0000-0000000008c4';
  r text;
BEGIN
  ASSERT NOT has_function_privilege('anon', 'public.link_profile_auth_uid(uuid,uuid)', 'EXECUTE'), 'anon cannot link';
  ASSERT NOT has_function_privilege('authenticated', 'public.link_profile_auth_uid(uuid,uuid)', 'EXECUTE'), 'members cannot link';
  r := public.link_profile_auth_uid(l1, '00000000-0000-0000-0000-0000000008c3');
  ASSERT r = 'linked', 'link: ' || r;
  ASSERT (SELECT auth_uid FROM public.profiles WHERE id = l1) = '00000000-0000-0000-0000-0000000008c3', 'auth_uid set';
  r := public.link_profile_auth_uid(l1, '00000000-0000-0000-0000-0000000008c5');
  ASSERT r = 'already_linked', 'no relink: ' || r;
  ASSERT (SELECT auth_uid FROM public.profiles WHERE id = l1) = '00000000-0000-0000-0000-0000000008c3', 'first link kept';
  r := public.link_profile_auth_uid(l2, '00000000-0000-0000-0000-0000000008c2');
  ASSERT r = 'uid_has_profile', 'sign-in with own row: ' || r;
  r := public.link_profile_auth_uid(l2, '00000000-0000-0000-0000-0000000008c3');
  ASSERT r = 'uid_has_profile', 'sign-in already linked: ' || r;
  r := public.link_profile_auth_uid('00000000-0000-0000-0000-0000000008c2',
    '00000000-0000-0000-0000-0000000008c5');
  ASSERT r = 'not_legacy', 'only older rows: ' || r;
  r := public.link_profile_auth_uid('00000000-0000-0000-0000-0000000008ff',
    '00000000-0000-0000-0000-0000000008c5');
  ASSERT r = 'not_found', 'missing row: ' || r;
  r := public.link_profile_auth_uid(l2, '00000000-0000-0000-0000-0000000008fe');
  ASSERT r = 'no_user', 'unknown sign-in: ' || r;
  ASSERT (SELECT auth_uid FROM public.profiles WHERE id = l2) IS NULL, 'refusals change nothing';
  -- Requests: the new type is allowed, one open request per sign-in and row.
  INSERT INTO public.account_requests (type, user_id, target_profile_id)
    VALUES ('profile_link', '00000000-0000-0000-0000-0000000008c5', l2);
  BEGIN
    INSERT INTO public.account_requests (type, user_id, target_profile_id)
      VALUES ('profile_link', '00000000-0000-0000-0000-0000000008c5', l2);
    RAISE EXCEPTION 'second open request should fail';
  EXCEPTION WHEN unique_violation THEN NULL;
  END;
  BEGIN
    INSERT INTO public.account_requests (type) VALUES ('sonstwas');
    RAISE EXCEPTION 'unknown type should fail';
  EXCEPTION WHEN check_violation THEN NULL;
  END;
  RAISE NOTICE 'profile link ok';
END $$;

-- v212: a bound, named row wins over the nameless row of the device sign-in;
-- a named own row stays first.
INSERT INTO auth.users (id) VALUES
  ('00000000-0000-0000-0000-000000000d01'), ('00000000-0000-0000-0000-000000000d02');
INSERT INTO public.profiles (id, username, role, auth_uid) VALUES
  ('00000000-0000-0000-0000-000000000d01', 'user_00000000000000000000000000000d01', 'user', NULL),
  ('00000000-0000-0000-0000-000000000d11', 'Haupt', 'user', '00000000-0000-0000-0000-000000000d01'),
  ('00000000-0000-0000-0000-000000000d02', 'Eigen', 'user', NULL),
  ('00000000-0000-0000-0000-000000000d12', 'Zweit', 'user', '00000000-0000-0000-0000-000000000d02');
DO $$
BEGIN
  PERFORM set_config('test.uid', '00000000-0000-0000-0000-000000000d01', true);
  ASSERT public.my_profile() ->> 'username' = 'Haupt', 'bound row wins over the nameless one';
  PERFORM set_config('test.uid', '00000000-0000-0000-0000-000000000d02', true);
  ASSERT public.my_profile() ->> 'username' = 'Eigen', 'a named own row stays first';
  RAISE NOTICE 'own profile order ok';
END $$;

-- v220: reconnect after a new installation.
\ir ../migrations/20261220_v220_link_after_reinstall.sql
\ir ../migrations/20261220_v220_link_after_reinstall.sql
INSERT INTO auth.users (id) VALUES
  ('00000000-0000-0000-0000-000000000f01'), ('00000000-0000-0000-0000-000000000f02'),
  ('00000000-0000-0000-0000-000000000f03');
INSERT INTO public.profiles (id, username, display_name, role) VALUES
  ('00000000-0000-0000-0000-000000000f01', 'user_00000000000000000000000000000f01', 'Wieder', 'user'),
  ('00000000-0000-0000-0000-000000000f02', 'user_00000000000000000000000000000f02', NULL, 'user'),
  ('00000000-0000-0000-0000-000000000f03', 'Anders', 'Anders', 'user'),
  ('00000000-0000-0000-0000-000000000f11', 'Wieder', 'Wieder', 'user'),
  ('00000000-0000-0000-0000-000000000f12', 'Leitung', 'Leitung', 'admin');
DO $$
DECLARE old_row uuid := '00000000-0000-0000-0000-000000000f11'; r text;
BEGIN
  ASSERT NOT has_function_privilege('authenticated', 'public.link_profile_auth_uid(uuid,uuid)', 'EXECUTE'), 'still server only';
  r := public.link_profile_auth_uid(old_row, '00000000-0000-0000-0000-000000000f01');
  ASSERT r = 'linked', 'the nameless device row is no obstacle: ' || r;
  ASSERT (SELECT display_name FROM public.profiles WHERE id = '00000000-0000-0000-0000-000000000f01') LIKE 'user_%', 'name shown once';
  PERFORM set_config('test.uid', '00000000-0000-0000-0000-000000000f01', true);
  ASSERT public.my_profile() ->> 'username' = 'Wieder', 'the new installation has the old account';
  r := public.link_profile_auth_uid(old_row, '00000000-0000-0000-0000-000000000f02');
  ASSERT r = 'linked', 'again after the next installation: ' || r;
  r := public.link_profile_auth_uid(old_row, '00000000-0000-0000-0000-000000000f03');
  ASSERT r = 'uid_has_profile', 'a named account is not replaced: ' || r;
  r := public.link_profile_auth_uid('00000000-0000-0000-0000-000000000f12', '00000000-0000-0000-0000-000000000f01');
  ASSERT r = 'team_account', 'team accounts stay closed: ' || r;
  ASSERT (SELECT auth_uid FROM public.profiles WHERE id = '00000000-0000-0000-0000-000000000f12') IS NULL, 'nothing changed';
  RAISE NOTICE 'link after reinstall ok';
END $$;

-- v224: rank of the team in the chat, points of a bound account.
\ir ../migrations/20261220_v224_rank_and_person.sql
\ir ../migrations/20261220_v224_rank_and_person.sql
INSERT INTO auth.users (id) VALUES ('00000000-0000-0000-0000-000000000b09') ON CONFLICT DO NOTHING;
INSERT INTO public.profiles (id, username, role, auth_uid) VALUES
  ('00000000-0000-0000-0000-000000000b01', 'RangRoot', 'root_admin', NULL),
  ('00000000-0000-0000-0000-000000000b02', 'RangAdmin', 'admin', NULL),
  ('00000000-0000-0000-0000-000000000b03', 'RangMod', 'moderator', NULL),
  ('00000000-0000-0000-0000-000000000b04', 'RangNutzer', 'user', '00000000-0000-0000-0000-000000000b09');
INSERT INTO public.chat_messages (id, room_id, user_id, username, content, message) VALUES
  ('00000000-0000-0000-0000-00000000ef01', 'r', '00000000-0000-0000-0000-000000000b02', 'RangAdmin', 'a', 'a'),
  ('00000000-0000-0000-0000-00000000ef02', 'r', '00000000-0000-0000-0000-000000000b09', 'RangNutzer', 'b', 'b');
SET ROLE authenticated;
SET test.uid = '00000000-0000-0000-0000-000000000b03';
SELECT public.delete_chat_message('00000000-0000-0000-0000-00000000ef01', NULL);
SELECT public.delete_chat_message('00000000-0000-0000-0000-00000000ef02', NULL);
DO $$ BEGIN
  ASSERT NOT (SELECT is_deleted FROM public.chat_messages WHERE id = '00000000-0000-0000-0000-00000000ef01'), 'moderator below admin';
  ASSERT (SELECT is_deleted FROM public.chat_messages WHERE id = '00000000-0000-0000-0000-00000000ef02'), 'moderator above member';
END $$;
SET test.uid = '00000000-0000-0000-0000-000000000b01';
SELECT public.delete_chat_message('00000000-0000-0000-0000-00000000ef01', NULL);
SET test.uid = '00000000-0000-0000-0000-000000000b09';
DO $$ BEGIN
  ASSERT (SELECT is_deleted FROM public.chat_messages WHERE id = '00000000-0000-0000-0000-00000000ef01'), 'root acts on everybody';
  ASSERT public.my_profile_id() = '00000000-0000-0000-0000-000000000b04', 'the bound profile';
  ASSERT (public.add_points('activity', 'challenge_1', 50) ->> 'added') = '50', 'a daily task is worth what it promises';
  ASSERT (public.add_points('activity', 'other', 50) ->> 'added') = '20', 'everything else as before';
  ASSERT (public.my_points() ->> 'total') = '70', 'points arrive in the bound profile';
END $$;
SET test.uid = '';
RESET ROLE;
DO $$ BEGIN
  ASSERT (SELECT xp FROM public.profiles WHERE id = '00000000-0000-0000-0000-000000000b04') = 70, 'stored there';
  RAISE NOTICE 'rank and person ok';
END $$;

-- v224: switched-off notifications.
CREATE TABLE public.user_push_preferences (
  user_id uuid UNIQUE, legacy_user_id text UNIQUE, disabled_types text[] NOT NULL DEFAULT '{}',
  dnd_until timestamptz, updated_at timestamptz NOT NULL DEFAULT now());
ALTER TABLE public.user_push_preferences ENABLE ROW LEVEL SECURITY;
\ir ../migrations/20261220_v224_rank_and_person.sql
SET ROLE authenticated;
SET test.uid = '00000000-0000-0000-0000-000000000b09';
INSERT INTO public.user_push_preferences (user_id, disabled_types) VALUES
  ('00000000-0000-0000-0000-000000000b09', '{like,comment}');
DO $$ BEGIN
  BEGIN
    INSERT INTO public.user_push_preferences (user_id, disabled_types) VALUES
      ('00000000-0000-0000-0000-000000000b02', '{system}');
    ASSERT false, 'a foreign row was written';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
END $$;
RESET ROLE;
DO $$ BEGIN
  ASSERT public.push_choice('00000000-0000-0000-0000-000000000b04') -> 'disabled_types' = '["comment", "like"]'::jsonb, 'found by profile';
  ASSERT public.push_choice('00000000-0000-0000-0000-000000000b09') -> 'disabled_types' = '["comment", "like"]'::jsonb, 'found by sign-in';
  ASSERT public.push_choice('00000000-0000-0000-0000-000000000b02') -> 'disabled_types' = '[]'::jsonb, 'others get everything';
  RAISE NOTICE 'push choice ok';
END $$;

-- v228: the main account and its device are one person.
ALTER TABLE public.profiles ADD COLUMN IF NOT EXISTS last_seen_at timestamptz;
-- The main account of the steps above is done; the name exists only once.
UPDATE public.profiles SET username = 'Frueher', role = 'user' WHERE lower(username) = 'weltenbibliothek';
CREATE TABLE public.call_members (call_id uuid, profile_id uuid, PRIMARY KEY (call_id, profile_id));
INSERT INTO auth.users (id) VALUES ('00000000-0000-0000-0000-000000000c02') ON CONFLICT DO NOTHING;
INSERT INTO public.profiles (id, username, display_name, role, xp) VALUES
  ('00000000-0000-0000-0000-000000000c01', 'Weltenbibliothek', 'Team', 'root_admin', 0),
  ('00000000-0000-0000-0000-000000000c02', 'user_00000000000000000000000000000c02', 'Max Muster', 'user', 0),
  ('00000000-0000-0000-0000-000000000c03', 'Altkonto', 'Altkonto', 'user', 0);
\ir ../migrations/20261220_v228_one_main_account.sql
\ir ../migrations/20261220_v228_one_main_account.sql
DO $$ BEGIN
  ASSERT (SELECT auth_uid IS NULL FROM public.profiles WHERE id = '00000000-0000-0000-0000-000000000c01'), 'a trial connects nobody';
  ASSERT (SELECT display_name = 'Max Muster' FROM public.profiles WHERE id = '00000000-0000-0000-0000-000000000c02'), 'a trial changes nothing';
END $$;
-- The device hangs on an older account: that must not be in the way.
UPDATE public.profiles SET auth_uid = '00000000-0000-0000-0000-000000000c02' WHERE id = '00000000-0000-0000-0000-000000000c03';
UPDATE public.profiles SET xp = 130 WHERE id = '00000000-0000-0000-0000-000000000c01';
UPDATE public.profiles SET xp = 75 WHERE id = '00000000-0000-0000-0000-000000000c02';
INSERT INTO public.point_events (profile_id, key, day, points) VALUES
  ('00000000-0000-0000-0000-000000000c01', 'achievement:first_read', current_date, 10),
  ('00000000-0000-0000-0000-000000000c02', 'achievement:first_read', current_date, 10),
  ('00000000-0000-0000-0000-000000000c02', 'achievement:curator', current_date, 65);
INSERT INTO public.achievement_progress (profile_id, achievement, progress) VALUES
  ('00000000-0000-0000-0000-000000000c01', 'reader_25', 3), ('00000000-0000-0000-0000-000000000c02', 'reader_25', 9);
INSERT INTO public.call_members VALUES
  ('00000000-0000-0000-0000-00000000ca11', '00000000-0000-0000-0000-000000000c02');
DO $$ BEGIN
  ASSERT public.connect_main_account('00000000-0000-0000-0000-000000000c02') = 'linked', 'connected';
  ASSERT public.connect_main_account('00000000-0000-0000-0000-000000000c02') = 'linked', 'again without harm';
  ASSERT (SELECT auth_uid = '00000000-0000-0000-0000-000000000c02' AND xp = 195 FROM public.profiles
          WHERE id = '00000000-0000-0000-0000-000000000c01'), 'points together, doubles once';
  ASSERT (SELECT xp = 0 AND display_name = username FROM public.profiles
          WHERE id = '00000000-0000-0000-0000-000000000c02'), 'the device is no second person';
  ASSERT (SELECT auth_uid IS NULL FROM public.profiles WHERE id = '00000000-0000-0000-0000-000000000c03'), 'the older link gave way';
  ASSERT (SELECT progress FROM public.achievement_progress WHERE profile_id = '00000000-0000-0000-0000-000000000c01' AND achievement = 'reader_25') = 9, 'best progress';
  ASSERT (SELECT count(*) FROM public.call_members WHERE profile_id = '00000000-0000-0000-0000-000000000c01') = 1, 'call log moved';
  UPDATE public.profiles SET last_seen_at = now() WHERE id = '00000000-0000-0000-0000-000000000c02';
  ASSERT (SELECT last_seen_at IS NOT NULL FROM public.profiles WHERE id = '00000000-0000-0000-0000-000000000c01'), 'seen with the device';
  -- Even a chosen name on the device row gives way to the main account.
  UPDATE public.profiles SET username = 'MaxMuster' WHERE id = '00000000-0000-0000-0000-000000000c02';
END $$;
SET ROLE authenticated;
SET test.uid = '00000000-0000-0000-0000-000000000c02';
DO $$ BEGIN
  ASSERT public.my_profile_id() = '00000000-0000-0000-0000-000000000c01', 'I am the main account';
  ASSERT public.my_profile() ->> 'role' = 'root_admin', 'with its role';
  BEGIN
    PERFORM public.connect_main_account('00000000-0000-0000-0000-000000000c02');
    ASSERT false, 'nobody connects from the app';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
  RAISE NOTICE 'one main account ok';
END $$;
RESET ROLE;
SET test.uid = '';
