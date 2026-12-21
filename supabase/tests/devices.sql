-- A phone can register again and again, and only its owner sees it (v260).
-- Runs in GitHub Actions against an empty test database.
\set ON_ERROR_STOP on
DO $$ BEGIN CREATE ROLE authenticated; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
CREATE SCHEMA auth;
CREATE FUNCTION auth.uid() RETURNS uuid LANGUAGE sql STABLE AS
  $$ SELECT nullif(current_setting('test.uid', true), '')::uuid $$;
CREATE TABLE public.user_devices (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  profile_id uuid, legacy_user_id text, fcm_token text NOT NULL UNIQUE,
  last_seen_at timestamptz NOT NULL DEFAULT now()
);
ALTER TABLE public.user_devices ENABLE ROW LEVEL SECURITY;
GRANT USAGE ON SCHEMA public, auth TO authenticated;
GRANT SELECT ON public.user_devices TO authenticated;

\ir ../migrations/20261221_v260_geraete_und_quellen.sql
\ir ../migrations/20261221_v260_geraete_und_quellen.sql

INSERT INTO public.user_devices (profile_id, legacy_user_id, fcm_token, last_seen_at) VALUES
  ('00000000-0000-0000-0000-000000000001', NULL, 'a', '2020-01-01'),
  ('00000000-0000-0000-0000-000000000002', 'user_2', 'b', '2020-01-01');
INSERT INTO public.user_devices (profile_id, fcm_token) VALUES ('00000000-0000-0000-0000-000000000001', 'a')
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
