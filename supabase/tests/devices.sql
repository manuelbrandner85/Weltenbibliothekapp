-- A phone can register again and again, and only the worker reads the list
-- (v91 and v260, which both run on every deploy).
-- Runs in GitHub Actions against an empty test database.
\set ON_ERROR_STOP on
DO $$ BEGIN CREATE ROLE anon; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE ROLE authenticated; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE ROLE service_role; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
ALTER ROLE service_role BYPASSRLS;
CREATE SCHEMA auth;
CREATE FUNCTION auth.uid() RETURNS uuid LANGUAGE sql STABLE AS
  $$ SELECT nullif(current_setting('test.uid', true), '')::uuid $$;
CREATE FUNCTION auth.role() RETURNS text LANGUAGE sql STABLE AS $$ SELECT current_user::text $$;
CREATE TABLE public.profiles (id uuid PRIMARY KEY, username text, role text);
GRANT USAGE ON SCHEMA public, auth TO anon, authenticated, service_role;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON TABLES TO anon, authenticated, service_role;

INSERT INTO public.profiles (id) VALUES
  ('00000000-0000-0000-0000-000000000001'), ('00000000-0000-0000-0000-000000000002');

-- v91 alone is already correct.
\ir ../migrations/20260518_v91_profile_invisible_auth_compat.sql
INSERT INTO public.user_devices (profile_id, legacy_user_id, fcm_token, platform, last_seen_at) VALUES
  ('00000000-0000-0000-0000-000000000001', NULL, 'a', 'android', '2020-01-01'),
  ('00000000-0000-0000-0000-000000000002', 'user_2', 'b', 'android', '2020-01-01');
INSERT INTO public.user_devices (profile_id, fcm_token, platform)
  VALUES ('00000000-0000-0000-0000-000000000001', 'a', 'android')
  ON CONFLICT (fcm_token) DO UPDATE SET profile_id = EXCLUDED.profile_id;
DO $$ BEGIN
  ASSERT (SELECT last_seen_at > now() - interval '1 minute' FROM public.user_devices WHERE fcm_token = 'a'), 'renewed';
END $$;
SET test.uid = '00000000-0000-0000-0000-000000000001';
SET ROLE authenticated;
DO $$ BEGIN
  ASSERT (SELECT string_agg(fcm_token, ',') FROM public.user_devices) = 'a', 'only the own phone';
END $$;
RESET ROLE;

-- The order of a deploy, twice.
\ir ../migrations/20261221_v260_geraete_und_quellen.sql
\ir ../migrations/20260518_v91_profile_invisible_auth_compat.sql
\ir ../migrations/20261221_v260_geraete_und_quellen.sql
UPDATE public.user_devices SET last_seen_at = '2020-01-01' WHERE fcm_token = 'b';
DO $$ BEGIN
  ASSERT (SELECT last_seen_at > now() - interval '1 minute' FROM public.user_devices WHERE fcm_token = 'b'), 'still renewed';
  ASSERT NOT has_table_privilege('anon', 'public.user_devices', 'SELECT'), 'anon';
  ASSERT NOT has_table_privilege('authenticated', 'public.user_devices', 'SELECT'), 'authenticated';
END $$;
SET ROLE service_role;
DO $$ BEGIN ASSERT (SELECT count(*) FROM public.user_devices) = 2, 'the worker reads all'; END $$;
RESET ROLE;
