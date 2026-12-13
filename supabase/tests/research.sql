-- Runs in GitHub Actions against an empty test database.
\set ON_ERROR_STOP on
DO $$ BEGIN CREATE ROLE anon; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE ROLE authenticated; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE ROLE service_role; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
CREATE SCHEMA auth;
GRANT USAGE ON SCHEMA auth TO anon, authenticated;
CREATE TABLE auth.users (id uuid PRIMARY KEY);
CREATE FUNCTION auth.uid() RETURNS uuid LANGUAGE sql STABLE AS
  $$ SELECT NULLIF(current_setting('test.uid', true), '')::uuid $$;
CREATE FUNCTION auth.role() RETURNS text LANGUAGE sql STABLE AS $$ SELECT 'anon'::text $$;
CREATE TABLE public.profiles (
  id uuid PRIMARY KEY, username text, role text, is_banned boolean DEFAULT false);

-- Every step runs twice, as on each release.
\ir ../migrations/20261212_v154_research_watch.sql
\ir ../migrations/20261212_v154_research_watch.sql
\ir ../migrations/20261213_v173_grosse_fragen.sql
\ir ../migrations/20261213_v173_grosse_fragen.sql
\ir ../migrations/20260608_v140_godmode_requests.sql
ALTER TABLE godmode_requests DROP CONSTRAINT godmode_requests_status_check;
ALTER TABLE godmode_requests ADD CONSTRAINT godmode_requests_status_check
  CHECK (status IN ('queued', 'planning'));
INSERT INTO godmode_requests (requested_by, title, status) VALUES ('x', 'x', 'planning');
\ir ../migrations/20260608_v140_godmode_requests.sql
\ir ../migrations/20260607_v134_module_scan_config.sql
\ir ../migrations/20260607_v134_module_scan_config.sql

INSERT INTO auth.users VALUES
  ('00000000-0000-0000-0000-000000000001'), ('00000000-0000-0000-0000-000000000002'),
  ('00000000-0000-0000-0000-000000000003');
INSERT INTO public.profiles (id, username) VALUES
  ('00000000-0000-0000-0000-000000000001', 'eins'), ('00000000-0000-0000-0000-000000000002', 'zwei'),
  ('00000000-0000-0000-0000-000000000003', 'drei');
INSERT INTO public.research_interests (user_id, topics, opted_in) VALUES
  ('00000000-0000-0000-0000-000000000001', '{Tesla,Atlantis}', true),
  ('00000000-0000-0000-0000-000000000002', '{" atlantis ",Mars}', true),
  ('00000000-0000-0000-0000-000000000003', '{Atlantis}', false);

SET ROLE authenticated;
SET test.uid = '00000000-0000-0000-0000-000000000001';
DO $$ BEGIN
  ASSERT (SELECT array_agg(username) FROM public.research_partners()) = '{zwei}', 'only opted-in partners';
  ASSERT (SELECT shared FROM public.research_partners()) = '{atlantis}', 'shared topic';
  INSERT INTO public.research_watches (topic) VALUES ('Nikola Tesla');
  ASSERT (SELECT count(id) FROM public.research_watches) = 1, 'own watch';
END $$;
SET test.uid = '00000000-0000-0000-0000-000000000002';
DO $$ BEGIN
  ASSERT (SELECT count(id) FROM public.research_watches) = 0, 'foreign watch stays hidden';
END $$;
SET test.uid = '00000000-0000-0000-0000-000000000003';
DO $$ BEGIN
  ASSERT (SELECT count(*) FROM public.research_partners()) = 0, 'nothing without opting in';
END $$;
RESET ROLE;
DO $$ BEGIN
  ASSERT (SELECT count(*) FROM ursprung_topics) >= 10, 'great questions';
  ASSERT (SELECT count(*) = count(DISTINCT slug) FROM ursprung_topics), 'each once';
END $$;
