-- Laeuft in GitHub Actions gegen eine leere Test-Datenbank.
\set ON_ERROR_STOP on
CREATE ROLE anon; CREATE ROLE authenticated; CREATE ROLE service_role BYPASSRLS;
CREATE SCHEMA auth;
GRANT USAGE ON SCHEMA auth TO authenticated;
CREATE TABLE auth.users (id uuid PRIMARY KEY);
CREATE FUNCTION auth.uid() RETURNS uuid LANGUAGE sql STABLE AS
  $$ SELECT NULLIF(current_setting('test.uid', true), '')::uuid $$;
CREATE TABLE public.profiles (id uuid PRIMARY KEY, username text, role text);
CREATE FUNCTION public.member_blocked(member uuid, live boolean) RETURNS boolean
  LANGUAGE sql AS $$ SELECT member::text LIKE '%c3' $$;
\ir ../migrations/20261208_v146_unseen_stories.sql
\ir ../migrations/20261208_v146_unseen_stories.sql
INSERT INTO auth.users VALUES ('00000000-0000-0000-0000-0000000000a1'),
  ('00000000-0000-0000-0000-0000000000b2'), ('00000000-0000-0000-0000-0000000000c3'),
  ('00000000-0000-0000-0000-0000000000d4');
INSERT INTO profiles SELECT id, 'name' || right(id::text, 2),
  CASE WHEN id::text LIKE '%d4' THEN 'admin' ELSE 'user' END FROM auth.users;

SET ROLE authenticated;
SET test.uid = '00000000-0000-0000-0000-0000000000a1';
INSERT INTO unseen_stories (story) VALUES ('Nachts klopfte es dreimal an der Tuer.');
INSERT INTO unseen_stories (story, with_name) VALUES ('Im Flur stand eine helle Gestalt.', true);
DO $$ BEGIN
  ASSERT (SELECT string_agg(name, ',' ORDER BY name) FROM unseen_stories) = ',namea1', 'Name nur auf Wunsch';
  BEGIN
    PERFORM user_id FROM unseen_stories;
    RAISE EXCEPTION 'Kennung lesbar';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
END $$;
SET test.uid = '00000000-0000-0000-0000-0000000000b2';
DELETE FROM unseen_stories WHERE id IS NOT NULL;
DO $$ BEGIN
  ASSERT (SELECT count(*) FROM unseen_stories) = 2, 'fremde Erlebnisse bleiben';
  ASSERT (SELECT count(*) FROM removable_unseen_stories()) = 0, 'nichts Eigenes';
END $$;
SET test.uid = '00000000-0000-0000-0000-0000000000c3';
DO $$ BEGIN
  INSERT INTO unseen_stories (story) VALUES ('Das darf ein gesperrtes Mitglied nicht.');
  RAISE EXCEPTION 'gesperrt und trotzdem geschrieben';
EXCEPTION WHEN insufficient_privilege THEN NULL; END $$;
SET test.uid = '00000000-0000-0000-0000-0000000000d4';
DELETE FROM unseen_stories WHERE name = '';
SET test.uid = '00000000-0000-0000-0000-0000000000a1';
DELETE FROM unseen_stories WHERE name <> '';
DO $$ BEGIN ASSERT (SELECT count(*) FROM unseen_stories) = 0, 'geloescht'; END $$;
