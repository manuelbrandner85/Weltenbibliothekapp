-- Tresor (v231): only the root admin and the people he unlocks read it, only
-- the root admin changes it. Runs in GitHub Actions against an empty test
-- database.
\set ON_ERROR_STOP on
SET client_encoding = 'UTF8';
DO $$ BEGIN CREATE ROLE anon; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE ROLE authenticated; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE ROLE service_role; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
CREATE SCHEMA auth;
GRANT USAGE ON SCHEMA auth TO anon, authenticated;
GRANT USAGE ON SCHEMA public TO anon, authenticated, service_role;
CREATE FUNCTION auth.uid() RETURNS uuid LANGUAGE sql STABLE AS
  $$ SELECT NULLIF(current_setting('test.uid', true), '')::uuid $$;
CREATE TABLE profiles (id uuid PRIMARY KEY, username text, display_name text, auth_uid uuid, role text);
GRANT SELECT ON profiles TO authenticated;

-- Stand-in for my_profile_id() of v228, same rules.
CREATE FUNCTION public.my_profile_id() RETURNS uuid
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT COALESCE((
    SELECT p.id FROM public.profiles p
    WHERE p.id = auth.uid() OR p.auth_uid = auth.uid()
    ORDER BY (p.auth_uid = auth.uid() AND p.role = 'root_admin') IS TRUE DESC,
      (p.id = auth.uid() AND COALESCE(p.username, '') NOT LIKE 'user\_%' AND COALESCE(p.username, '') <> '') DESC,
      (p.auth_uid = auth.uid()) IS TRUE DESC
    LIMIT 1), auth.uid())
$$;
GRANT EXECUTE ON FUNCTION public.my_profile_id() TO authenticated;

-- The root admin signs in with the account f1 bound to his main profile r1.
INSERT INTO profiles (id, username, display_name, auth_uid, role) VALUES
  ('00000000-0000-0000-0000-0000000000a1', 'Weltenbibliothek', 'Inhaber', '00000000-0000-0000-0000-0000000000f1', 'root_admin'),
  ('00000000-0000-0000-0000-0000000000b2', 'Ben', 'Ben', NULL, NULL),
  ('00000000-0000-0000-0000-0000000000c3', 'Clara', 'Clara', NULL, 'admin'),
  -- two people whose names differ only in case
  ('00000000-0000-0000-0000-0000000000d4', 'Dora', 'Dora M.', NULL, NULL),
  ('00000000-0000-0000-0000-0000000000e5', 'DORA', 'Dora K.', NULL, NULL);

\ir ../migrations/20261220_v231_tresor.sql
-- Every push runs the file again.
\ir ../migrations/20261220_v231_tresor.sql

CREATE FUNCTION refused(p_sql text) RETURNS boolean LANGUAGE plpgsql AS $$
BEGIN
  EXECUTE p_sql;
  RETURN false;
EXCEPTION WHEN insufficient_privilege OR check_violation THEN
  RETURN true;
END $$;

DO $$ BEGIN
  ASSERT (SELECT count(*) FROM tresor_entries) >= 60, 'entries are there';
  ASSERT (SELECT count(*) FROM tresor_entries WHERE world = 'materie' AND section = 'Epstein-Akten') >= 10, 'Epstein files';
  ASSERT (SELECT count(DISTINCT world) FROM tresor_entries) = 4, 'all four worlds';
  ASSERT (SELECT count(*) FROM tresor_entries WHERE url !~ '^https://') = 0, 'only https';
  ASSERT (SELECT count(*) FROM tresor_entries WHERE search @@ plainto_tsquery('german', 'Abkommen')) >= 1, 'full text search';
  ASSERT (SELECT count(*) FROM tresor_links) >= 5, 'links with proof';
END $$;

SET ROLE authenticated;

-- ── An ordinary member sees nothing and changes nothing ───────────────────
SET test.uid = '00000000-0000-0000-0000-0000000000b2';
DO $$ BEGIN
  ASSERT (SELECT count(*) FROM tresor_entries) = 0, 'locked for members';
  ASSERT (SELECT count(*) FROM tresor_people) = 0, 'people locked too';
  ASSERT (SELECT count(*) FROM tresor_links) = 0, 'links locked too';
  ASSERT NOT (tresor_status() ->> 'allowed')::boolean, 'status says no';
  ASSERT tresor_grant('Ben') ->> 'error' LIKE 'Nur der Hauptadmin%', 'cannot unlock himself';
  ASSERT refused($q$INSERT INTO tresor_access (user_id) VALUES ('00000000-0000-0000-0000-0000000000b2')$q$), 'no back door';
END $$;

-- ── Another admin is no root admin ────────────────────────────────────────
SET test.uid = '00000000-0000-0000-0000-0000000000c3';
DO $$ BEGIN
  ASSERT (SELECT count(*) FROM tresor_entries) = 0, 'admins are locked as well';
  ASSERT tresor_grant('Clara') ->> 'error' IS NOT NULL, 'admin cannot unlock';
END $$;

-- ── The root admin, signed in with his bound account ──────────────────────
SET test.uid = '00000000-0000-0000-0000-0000000000f1';
DO $$ BEGIN
  ASSERT (tresor_status() ->> 'root')::boolean, 'root is recognised';
  ASSERT (SELECT count(*) FROM tresor_entries) >= 60, 'root reads all';
  ASSERT tresor_grant('nobody') ->> 'error' LIKE 'Diesen Benutzernamen%', 'unknown name';
  ASSERT tresor_grant('Weltenbibliothek') ->> 'error' LIKE 'Der Hauptadmin%', 'root needs no unlock';
  ASSERT (tresor_grant(' ben ') ->> 'ok')::boolean, 'one profile in any case';
  ASSERT (tresor_grant('Ben') ->> 'ok')::boolean, 'twice does no harm';
  ASSERT tresor_grant('dora') ->> 'error' LIKE 'Mehrere Profile%', 'never guesses between two';
  ASSERT (SELECT count(*) FROM tresor_access WHERE user_id IN
    ('00000000-0000-0000-0000-0000000000d4', '00000000-0000-0000-0000-0000000000e5')) = 0, 'nobody unlocked by the guess';
  ASSERT (tresor_grant('Dora') ->> 'ok')::boolean, 'exact name wins';
  ASSERT (SELECT count(*) FROM tresor_access WHERE user_id = '00000000-0000-0000-0000-0000000000d4') = 1, 'the right Dora';
  ASSERT (SELECT count(*) FROM tresor_search('dor')) = 2, 'both in the list';
  ASSERT (SELECT count(*) FROM tresor_search('dor') WHERE unlocked) = 1, 'list shows who is in';
  ASSERT (SELECT count(*) FROM tresor_search('d')) = 0, 'two letters at least';
  ASSERT (tresor_grant_user('00000000-0000-0000-0000-0000000000e5') ->> 'ok')::boolean, 'unlock from the list';
  ASSERT tresor_grant_user('00000000-0000-0000-0000-000000000099') ->> 'error' IS NOT NULL, 'unknown profile';
  ASSERT tresor_grant_user('00000000-0000-0000-0000-0000000000a1') ->> 'error' LIKE 'Der Hauptadmin%', 'root by id';
  ASSERT (SELECT count(*) FROM tresor_access_list()) = 3, 'list of unlocked people';
END $$;
UPDATE tresor_entries SET summary = summary WHERE id = 'cryptome';

-- ── Ben now reads, but still writes nothing ───────────────────────────────
SET test.uid = '00000000-0000-0000-0000-0000000000b2';
DO $$ BEGIN
  ASSERT (tresor_status() ->> 'allowed')::boolean, 'status says yes';
  ASSERT (SELECT count(*) FROM tresor_entries) >= 60, 'unlocked member reads';
  ASSERT (SELECT count(*) FROM tresor_access_list()) = 0, 'list only for root';
  ASSERT (SELECT count(*) FROM tresor_search('dor')) = 0, 'search only for root';
  ASSERT tresor_grant_user('00000000-0000-0000-0000-0000000000c3') ->> 'error' IS NOT NULL, 'no unlocking by id';
  ASSERT (SELECT count(*) FROM tresor_access) = 1, 'sees his own unlock';
END $$;
UPDATE tresor_entries SET title = 'x' WHERE id = 'cryptome';
DELETE FROM tresor_entries WHERE id = 'cryptome';
SET test.uid = '00000000-0000-0000-0000-0000000000f1';
DO $$ BEGIN
  ASSERT (SELECT title FROM tresor_entries WHERE id = 'cryptome') = 'Cryptome', 'member changed nothing';
  ASSERT (tresor_revoke('00000000-0000-0000-0000-0000000000b2') ->> 'ok')::boolean, 'lock again';
END $$;
SET test.uid = '00000000-0000-0000-0000-0000000000b2';
DO $$ BEGIN
  ASSERT (SELECT count(*) FROM tresor_entries) = 0, 'locked again';
END $$;

-- ── Signed out ────────────────────────────────────────────────────────────
SET test.uid = '';
DO $$ BEGIN
  ASSERT (SELECT count(*) FROM tresor_entries) = 0, 'signed out sees nothing';
END $$;
RESET ROLE;
SELECT 'tresor ok';
