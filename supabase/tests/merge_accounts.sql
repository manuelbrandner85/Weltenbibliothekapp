-- Two accounts become one (v378): everything moves, nothing counts twice.
\set ON_ERROR_STOP on
DO $$ BEGIN CREATE ROLE anon; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE ROLE authenticated; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE ROLE service_role; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
CREATE SCHEMA auth;
CREATE TABLE auth.users (id uuid PRIMARY KEY);
CREATE FUNCTION auth.uid() RETURNS uuid LANGUAGE sql STABLE AS $$ SELECT NULL::uuid $$;
CREATE FUNCTION public.caller_is_service() RETURNS boolean LANGUAGE sql AS $$ SELECT true $$;
CREATE FUNCTION public.my_profile_id() RETURNS uuid LANGUAGE sql AS $$ SELECT NULL::uuid $$;
CREATE FUNCTION public.role_rank(p_role text) RETURNS integer LANGUAGE sql AS
  $$ SELECT CASE p_role WHEN 'root_admin' THEN 3 WHEN 'admin' THEN 2 WHEN 'moderator' THEN 1 ELSE 0 END $$;

CREATE TABLE public.profiles (
  id uuid PRIMARY KEY, username text UNIQUE, display_name text, role text DEFAULT 'user', xp integer DEFAULT 0,
  is_banned boolean DEFAULT false, legacy_user_id text UNIQUE, auth_uid uuid UNIQUE, bio text, birth_date date,
  avatar_url text, created_at timestamptz DEFAULT now());
CREATE FUNCTION public.member_blocked(member uuid, live boolean) RETURNS boolean LANGUAGE sql AS
  $$ SELECT EXISTS (SELECT 1 FROM public.profiles WHERE id = member AND is_banned) $$;
CREATE TABLE public.point_events (profile_id uuid REFERENCES public.profiles(id) ON DELETE CASCADE,
  key text, day date, points int, PRIMARY KEY (profile_id, key));
CREATE TABLE public.points_by_day (profile_id uuid REFERENCES public.profiles(id) ON DELETE CASCADE,
  day date, points int, PRIMARY KEY (profile_id, day));
CREATE TABLE public.module_xp_awards (user_id text, kind text, module_code text, xp int, PRIMARY KEY (user_id, kind, module_code));
CREATE TABLE public.chat_messages (id int PRIMARY KEY, user_id uuid, username text, content text);
CREATE TABLE public.user_materie_progress (id serial PRIMARY KEY, user_id text, module_code text,
  completed_at timestamptz, test_passed boolean DEFAULT false, UNIQUE (user_id, module_code));
CREATE TABLE public.dream_journal (id int PRIMARY KEY, user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE, t text);
CREATE TABLE public.followers (follower_id uuid REFERENCES auth.users(id) ON DELETE CASCADE,
  following_id uuid REFERENCES auth.users(id) ON DELETE CASCADE, UNIQUE (follower_id, following_id), CHECK (follower_id <> following_id));
CREATE TABLE public.guild_members (id serial PRIMARY KEY, guild_id int, user_id uuid REFERENCES auth.users(id) ON DELETE CASCADE,
  role text, joined_at timestamptz DEFAULT now(), UNIQUE (guild_id, user_id));
CREATE TABLE public.bookmark_collections (id int PRIMARY KEY, user_id text, name text, UNIQUE (user_id, name));
CREATE TABLE public.bookmark_items (id int PRIMARY KEY, collection int REFERENCES public.bookmark_collections(id) ON DELETE CASCADE);
CREATE TABLE public.friendships (a uuid REFERENCES public.profiles(id) ON DELETE CASCADE, b uuid REFERENCES public.profiles(id) ON DELETE CASCADE,
  asked_by uuid, status text, created_at timestamptz DEFAULT now(), answered_at timestamptz,
  PRIMARY KEY (a, b), CHECK (a < b), CHECK (asked_by IN (a, b)));
CREATE TABLE public.dm_chats (id int PRIMARY KEY, kind text DEFAULT 'direct', pair text UNIQUE);
-- the real table has a uuid here
ALTER TABLE public.dm_chats ALTER COLUMN id TYPE uuid USING lpad(id::text, 32, '0')::uuid;
CREATE TABLE public.dm_members (chat_id uuid REFERENCES public.dm_chats(id) ON DELETE CASCADE,
  profile_id uuid REFERENCES public.profiles(id) ON DELETE CASCADE, joined_at timestamptz, cleared_at timestamptz, PRIMARY KEY (chat_id, profile_id));
CREATE TABLE public.dm_messages (id int PRIMARY KEY, chat_id uuid REFERENCES public.dm_chats(id) ON DELETE CASCADE,
  profile_id uuid REFERENCES public.profiles(id) ON DELETE SET NULL, content text);
CREATE TABLE public.dm_reactions (message_id int, profile_id uuid, chat_id uuid REFERENCES public.dm_chats(id) ON DELETE CASCADE);
CREATE TABLE public.username_change_requests (id serial PRIMARY KEY, profile_id uuid REFERENCES public.profiles(id) ON DELETE CASCADE,
  status text, UNIQUE (profile_id, status) DEFERRABLE INITIALLY DEFERRED);
CREATE TABLE public.admin_audit_log (id serial PRIMARY KEY, target_id text, target_username text);
CREATE TABLE public.tresor_marks (id int PRIMARY KEY, user_id uuid REFERENCES public.profiles(id) ON DELETE CASCADE,
  note text, created_at timestamptz, updated_at timestamptz);
CREATE TABLE public.user_blocks (blocker uuid REFERENCES public.profiles(id) ON DELETE CASCADE,
  blocked uuid REFERENCES public.profiles(id) ON DELETE CASCADE, PRIMARY KEY (blocker, blocked), CHECK (blocker <> blocked));
CREATE TABLE public.user_restrictions (user_id text, username text, scope text, is_permanent boolean DEFAULT false, expires_at timestamptz);
CREATE TABLE public.live_room_bans (room_name text, identity text, until timestamptz);
CREATE TABLE public.prediction_votes (id int PRIMARY KEY, user_id text, legacy_user_id text);

\ir ../migrations/20261223_v378_merge_accounts.sql
\ir ../migrations/20261223_v378_merge_accounts.sql
CREATE TRIGGER tresor_marks_stamp BEFORE INSERT OR UPDATE ON public.tresor_marks
  FOR EACH ROW EXECUTE FUNCTION public.tresor_marks_stamp();

-- o = old, n = new, x = a friend, t = team, z = blocked, l = no sign-in,
-- w = a third person whose things must not change
\set o '''f0000000-0000-0000-0000-000000000001'''
\set n '''10000000-0000-0000-0000-000000000002'''
\set x '''80000000-0000-0000-0000-000000000003'''
\set t '''80000000-0000-0000-0000-000000000004'''
\set z '''80000000-0000-0000-0000-000000000005'''
\set l '''80000000-0000-0000-0000-000000000006'''
INSERT INTO auth.users VALUES (:o), (:n), (:x), (:t), (:z);
INSERT INTO public.profiles (id, username, xp, role, is_banned, legacy_user_id, bio, birth_date, created_at) VALUES
  (:o, 'altname', 500, 'user', false, 'user_123_ab', 'Alte Bio', '1980-05-05', '2026-01-01'),
  (:n, 'neuname', 80, 'user', false, NULL, '', NULL, '2026-12-01'),
  (:x, 'freund', 10, 'user', false, NULL, 'x', NULL, now()),
  (:t, 'team', 0, 'moderator', false, NULL, NULL, NULL, now()),
  (:z, 'boese', 0, 'user', true, NULL, NULL, NULL, now()),
  (:l, 'ohne', 0, 'user', false, 'user_9_x', NULL, NULL, now());
INSERT INTO public.point_events VALUES (:o, 'achievement:first_read', '2026-01-02', 10), (:o, 'once:a', '2026-01-02', 90),
  (:n, 'achievement:first_read', '2026-12-02', 10);
INSERT INTO public.points_by_day VALUES (:o, '2026-12-02', 5), (:n, '2026-12-02', 7), (:o, '2026-01-02', 100);
INSERT INTO public.module_xp_awards VALUES (:o, 'm', 'M-1', 30), (:n, 'm', 'M-1', 30), (:o, 'm', 'M-2', 30);
INSERT INTO public.chat_messages VALUES (1, :o, 'altname', 'hallo'), (2, :x, 'freund', 'hi');
INSERT INTO public.user_materie_progress (user_id, module_code, completed_at, test_passed) VALUES
  (:o, 'M-1', '2026-02-02', true), (:n, 'M-1', NULL, false), (:o, 'M-2', '2026-02-03', true), (:x, 'M-1', NULL, false);
INSERT INTO public.dream_journal VALUES (1, :o, 'Traum');
INSERT INTO public.followers VALUES (:o, :n), (:o, :x), (:n, :x), (:x, :o);
INSERT INTO public.guild_members (guild_id, user_id, role, joined_at) VALUES (1, :o, 'leader', '2026-01-01'), (1, :n, 'member', '2026-12-01');
INSERT INTO public.bookmark_collections VALUES (1, :o, 'Lesen'), (2, :n, 'Lesen'), (3, :o, 'Später');
INSERT INTO public.bookmark_items VALUES (1, 1), (2, 2), (3, 3);
INSERT INTO public.friendships VALUES (:x, :o, :o, 'accepted', '2026-02-01', '2026-02-02'), (:n, :x, :n, 'pending', now(), NULL),
  (:n, :o, :o, 'accepted', now(), now());
INSERT INTO public.dm_chats VALUES
  ('00000000-0000-0000-0000-0000000000c1', 'direct', '80000000-0000-0000-0000-000000000003:f0000000-0000-0000-0000-000000000001'),
  ('00000000-0000-0000-0000-0000000000c2', 'direct', '10000000-0000-0000-0000-000000000002:80000000-0000-0000-0000-000000000003'),
  ('00000000-0000-0000-0000-0000000000c3', 'direct', '80000000-0000-0000-0000-000000000004:f0000000-0000-0000-0000-000000000001');
INSERT INTO public.dm_members VALUES
  ('00000000-0000-0000-0000-0000000000c1', :o, '2026-02-01'), ('00000000-0000-0000-0000-0000000000c1', :x, '2026-02-01'),
  ('00000000-0000-0000-0000-0000000000c2', :n, '2026-12-01'), ('00000000-0000-0000-0000-0000000000c2', :x, '2026-12-01'),
  ('00000000-0000-0000-0000-0000000000c3', :o, '2026-03-01'), ('00000000-0000-0000-0000-0000000000c3', :t, '2026-03-01');
INSERT INTO public.dm_messages VALUES (1, '00000000-0000-0000-0000-0000000000c1', :o, 'alt'), (2, '00000000-0000-0000-0000-0000000000c2', :n, 'neu'),
  (3, '00000000-0000-0000-0000-0000000000c3', :o, 'team');
INSERT INTO public.username_change_requests (profile_id, status) VALUES (:o, 'pending'), (:n, 'approved'), (:o, 'approved');
INSERT INTO public.admin_audit_log (target_id, target_username) VALUES (:o, 'altname');
ALTER TABLE public.tresor_marks DISABLE TRIGGER USER;
INSERT INTO public.tresor_marks VALUES (1, :o, 'Notiz');
ALTER TABLE public.tresor_marks ENABLE TRIGGER USER;
INSERT INTO public.prediction_votes VALUES (1, 'user_123_ab', 'user_123_ab');

CREATE FUNCTION pg_temp.must(ok boolean, what text) RETURNS void LANGUAGE plpgsql AS
  $$ BEGIN IF ok IS NOT TRUE THEN RAISE EXCEPTION 'FAILED: %', what; END IF; END $$;

-- Refused, nothing happens.
SELECT pg_temp.must(public.merge_profiles(:o, :o) ->> 'result' = 'same', 'same');
SELECT pg_temp.must(public.merge_profiles(:t, :n, '', '', true) ->> 'result' = 'team_account', 'team');
SELECT pg_temp.must(public.merge_profiles(:z, :n, '', '', true) ->> 'result' = 'blocked', 'blocked old');
SELECT pg_temp.must(public.merge_profiles(:o, :z, '', '', true) ->> 'result' = 'blocked', 'blocked new');
SELECT pg_temp.must(public.merge_profiles(:o, :l, '', '', true) ->> 'result' = 'no_sign_in', 'no sign-in');
SELECT pg_temp.must(public.merge_profiles(gen_random_uuid(), :n) ->> 'result' = 'not_found', 'not found');

-- A block for one area or one live room counts too; one that is over does not.
INSERT INTO public.user_restrictions VALUES (:o, NULL, 'comment', false, now() + interval '1 day');
SELECT pg_temp.must(public.merge_profiles(:o, :n, '', '', true) ->> 'result' = 'blocked', 'area block of the old account');
UPDATE public.user_restrictions SET user_id = 'user_123_ab', is_permanent = true, expires_at = NULL;
SELECT pg_temp.must(public.merge_profiles(:o, :n, '', '', true) ->> 'result' = 'blocked', 'area block by device id');
UPDATE public.user_restrictions SET user_id = 'someone', username = 'AltName';
SELECT pg_temp.must(public.merge_profiles(:o, :n, '', '', true) ->> 'result' = 'blocked', 'area block by name only');
UPDATE public.user_restrictions SET user_id = :n, username = NULL;
SELECT pg_temp.must(public.merge_profiles(:o, :n, '', '', true) ->> 'result' = 'blocked', 'area block of the new account');
UPDATE public.user_restrictions SET is_permanent = false, expires_at = now() - interval '1 day';
INSERT INTO public.live_room_bans VALUES ('r', 'Altname', now() + interval '1 hour');
SELECT pg_temp.must(public.merge_profiles(:o, :n, '', '', true) ->> 'result' = 'blocked', 'live room ban');
\ir ../migrations/20261223_v378_merge_accounts.sql
SELECT pg_temp.must(obj_description('public.merge_profiles(uuid,uuid,text,text,boolean)'::regprocedure, 'pg_proc') IS NOT DISTINCT FROM NULL
  OR (SELECT count(*) FROM public.profile_merges) = 0, 'the trial leaves nothing behind');
DELETE FROM public.live_room_bans;
\ir ../migrations/20261223_v378_merge_accounts.sql
SELECT pg_temp.must(obj_description('public.merge_profiles(uuid,uuid,text,text,boolean)'::regprocedure, 'pg_proc') = 'tried v378'
  AND (SELECT count(*) FROM public.profile_merges) = 0 AND (SELECT count(*) FROM public.profiles) = 6, 'tried once and taken back');
-- the friend emptied the old chat; the team member blocked the old account
UPDATE public.dm_members SET cleared_at = '2026-05-05' WHERE chat_id = '00000000-0000-0000-0000-0000000000c1' AND profile_id = :x;
INSERT INTO public.user_blocks VALUES (:t, :o);
INSERT INTO public.friendships VALUES (:n, :t, :n, 'accepted', now(), now());

-- The preview tells the numbers and changes nothing.
CREATE TEMP TABLE before AS SELECT md5(string_agg(p::text, '|' ORDER BY id)) AS h FROM public.profiles p;
CREATE TEMP TABLE pre AS SELECT public.merge_profiles(:o, :n) AS j;
SELECT pg_temp.must((SELECT j ->> 'result' FROM pre) = 'preview', 'preview');
SELECT pg_temp.must((SELECT h FROM before) = (SELECT md5(string_agg(p::text, '|' ORDER BY id)) FROM public.profiles p), 'preview changed a profile');
SELECT pg_temp.must((SELECT count(*) FROM public.dream_journal WHERE user_id = :o) = 1, 'preview moved something');
SELECT pg_temp.must((SELECT count(*) FROM public.profile_merges) = 0, 'preview wrote the list');

CREATE TEMP TABLE done AS SELECT public.merge_profiles(:o, :n, 'Weltenbibliothek', 'doppelt', true) AS j;
SELECT j FROM done;
SELECT pg_temp.must((SELECT j - 'result' FROM done) = (SELECT j - 'result' FROM pre), 'preview differs from the merge');
SELECT pg_temp.must((SELECT j ->> 'result' FROM done) = 'merged', 'merged');
SELECT pg_temp.must(NOT EXISTS (SELECT 1 FROM public.profiles WHERE id = :o) AND NOT EXISTS (SELECT 1 FROM auth.users WHERE id = :o), 'old is gone');
-- 80 + 500 - 10 (same achievement) - 30 (same module)
SELECT pg_temp.must((SELECT xp FROM public.profiles WHERE id = :n) = 540, 'points');
SELECT pg_temp.must((SELECT username = 'neuname' AND bio = 'Alte Bio' AND birth_date = '1980-05-05' AND role = 'user'
  AND legacy_user_id = 'user_123_ab' AND created_at < '2026-02-01' FROM public.profiles WHERE id = :n), 'profile details');
SELECT pg_temp.must((SELECT count(*) FROM public.point_events WHERE profile_id = :n) = 2, 'events');
SELECT pg_temp.must((SELECT points FROM public.points_by_day WHERE profile_id = :n AND day = '2026-12-02') = 12, 'points of a day');
SELECT pg_temp.must((SELECT user_id = :n AND username = 'neuname' FROM public.chat_messages WHERE id = 1), 'chat');
SELECT pg_temp.must((SELECT username = 'freund' FROM public.chat_messages WHERE id = 2), 'chat of others');
SELECT pg_temp.must((SELECT count(*) = 2 AND bool_and(test_passed) AND bool_and(completed_at IS NOT NULL)
  FROM public.user_materie_progress WHERE user_id = :n), 'progress keeps the better one');
SELECT pg_temp.must((SELECT NOT test_passed FROM public.user_materie_progress WHERE user_id = :x), 'progress of others');
SELECT pg_temp.must((SELECT user_id = :n FROM public.dream_journal WHERE id = 1), 'journal');
SELECT pg_temp.must((SELECT count(*) FROM public.followers) = 2, 'followers');
SELECT pg_temp.must((SELECT count(*) = 1 AND bool_and(role = 'leader' AND user_id = :n AND joined_at < '2026-02-01') FROM public.guild_members), 'guild');
SELECT pg_temp.must((SELECT count(*) FROM public.bookmark_items) = 3 AND (SELECT collection = 2 FROM public.bookmark_items WHERE id = 1), 'items of a double folder');
SELECT pg_temp.must((SELECT count(*) = 1 AND bool_and(a = :n AND b = :x AND status = 'accepted') FROM public.friendships), 'friends');
SELECT pg_temp.must((SELECT count(*) FROM public.dm_messages WHERE chat_id = '00000000-0000-0000-0000-0000000000c2' AND profile_id = :n) = 2, 'direct chat is one');
SELECT pg_temp.must((SELECT bool_and(joined_at < '2026-03-01') FROM public.dm_members WHERE chat_id = '00000000-0000-0000-0000-0000000000c2'), 'old messages visible');
SELECT pg_temp.must((SELECT cleared_at = '2026-05-05' FROM public.dm_members WHERE chat_id = '00000000-0000-0000-0000-0000000000c2' AND profile_id = :x)
  AND (SELECT cleared_at IS NULL FROM public.dm_members WHERE chat_id = '00000000-0000-0000-0000-0000000000c2' AND profile_id = :n), 'an emptied chat stays empty');
SELECT pg_temp.must((SELECT count(*) = 1 AND bool_and(blocker = :t AND blocked = :n) FROM public.user_blocks), 'the block moves');
SELECT pg_temp.must((SELECT pair FROM public.dm_chats WHERE id = '00000000-0000-0000-0000-0000000000c3')
  = '10000000-0000-0000-0000-000000000002:80000000-0000-0000-0000-000000000004', 'pair of the other chat');
SELECT pg_temp.must((SELECT count(*) = 1 AND bool_and(status = 'approved') FROM public.username_change_requests), 'name requests');
SELECT pg_temp.must((SELECT target_id::uuid = :o FROM public.admin_audit_log), 'the log stays');
SELECT pg_temp.must((SELECT user_id = :n FROM public.tresor_marks), 'marks');
SELECT pg_temp.must((SELECT user_id::uuid = :n AND legacy_user_id = 'user_123_ab' FROM public.prediction_votes), 'votes by device id');
SELECT pg_temp.must((SELECT old_profile ->> 'username' = 'altname' AND merged_by = 'Weltenbibliothek' FROM public.profile_merges), 'list');
SELECT pg_temp.must(NOT has_function_privilege('authenticated', 'public.merge_profiles(uuid,uuid,text,text,boolean)', 'EXECUTE')
  AND NOT has_table_privilege('authenticated', 'public.profile_merges', 'SELECT'), 'rights');

-- An old device profile that hangs on the sign-in of the new account.
INSERT INTO public.profiles (id, username, legacy_user_id) VALUES ('90000000-0000-0000-0000-000000000009', 'geraet', 'user_77_z');
UPDATE public.profiles SET auth_uid = :x WHERE username = 'geraet';
SELECT pg_temp.must(public.merge_profiles('90000000-0000-0000-0000-000000000009', :x, '', '', true) ->> 'result' = 'merged', 'bound device');
SELECT pg_temp.must(EXISTS (SELECT 1 FROM auth.users WHERE id = :x), 'the sign-in of the new account stays');
\echo merge_accounts ok
