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
  id uuid PRIMARY KEY, username text, role text,
  is_banned boolean DEFAULT false, last_seen_at timestamptz);
GRANT SELECT ON public.profiles TO authenticated;
CREATE PUBLICATION supabase_realtime;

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
\ir ../migrations/20261213_v174_missing_tables.sql
\ir ../migrations/20261213_v174_missing_tables.sql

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

-- v174: own rows only, reports for staff, nothing for visitors
UPDATE public.profiles SET role = 'admin' WHERE username = 'drei';
SET ROLE authenticated;
SET test.uid = '00000000-0000-0000-0000-000000000001';
INSERT INTO public.investigation_boards (user_id, title)
  VALUES ('00000000-0000-0000-0000-000000000001', 'Tafel');
INSERT INTO public.research_documents (title, source_name, original_url) VALUES ('a', 'b', 'c');
INSERT INTO public.reported_posts (post_id, reporter_id, reason)
  VALUES ('p1', '00000000-0000-0000-0000-000000000001', 'spam');
INSERT INTO public.research_timeline
  (title, date_display, date_sort, description, category, suggested_by, verified)
  VALUES ('x', '1971', '1971-01-01', 'y', 'leak', '00000000-0000-0000-0000-000000000001', false);
DO $$ BEGIN
  ASSERT public.touch_auth_presence(), 'presence';
  ASSERT (SELECT count(*) FROM public.reported_posts) = 0, 'reports are for staff';
  BEGIN
    INSERT INTO public.research_timeline
      (title, date_display, date_sort, description, category, suggested_by, verified)
      VALUES ('x', '1971', '1971-01-01', 'y', 'leak', '00000000-0000-0000-0000-000000000001', true);
    ASSERT false, 'a suggestion cannot verify itself';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
  BEGIN
    INSERT INTO public.admin_actions (admin_id, admin_username, target_user_id, target_username, action_type)
      VALUES ('1', 'x', '2', 'y', 'ban');
    ASSERT false, 'members do not write the log';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
  BEGIN
    PERFORM count(*) FROM public.client_errors;
    ASSERT false, 'worker only';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
END $$;
SET test.uid = '00000000-0000-0000-0000-000000000002';
DO $$ BEGIN
  ASSERT (SELECT count(*) FROM public.investigation_boards) = 0, 'foreign board';
  ASSERT (SELECT count(*) FROM public.research_documents) = 0, 'foreign document';
  ASSERT (SELECT count(*) FROM public.research_timeline) = 0, 'unverified suggestion';
END $$;
SET test.uid = '00000000-0000-0000-0000-000000000003';
UPDATE public.reported_posts SET status = 'dismissed';
UPDATE public.research_timeline SET verified = true;
INSERT INTO public.admin_actions (admin_id, admin_username, target_user_id, target_username, action_type)
  VALUES ('3', 'drei', '2', 'zwei', 'warning');
DO $$ BEGIN
  ASSERT (SELECT status FROM public.reported_posts) = 'dismissed', 'staff decides';
  ASSERT (SELECT count(*) FROM public.investigation_boards) = 0, 'boards stay private';
END $$;
RESET ROLE;
SET ROLE anon;
DO $$ BEGIN
  ASSERT (SELECT count(*) FROM public.research_timeline) = 1, 'verified events are public';
END $$;
RESET ROLE;
