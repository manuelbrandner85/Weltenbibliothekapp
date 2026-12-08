-- Laeuft in GitHub Actions gegen eine leere Test-Datenbank.
\set ON_ERROR_STOP on
DO $$ BEGIN CREATE ROLE anon; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE ROLE authenticated; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
CREATE SCHEMA auth;
CREATE TABLE auth.users (id uuid PRIMARY KEY);
CREATE FUNCTION auth.uid() RETURNS uuid LANGUAGE sql STABLE AS $$ SELECT NULL::uuid $$;
CREATE TABLE public.profiles (id uuid PRIMARY KEY);
\ir ../migrations/20260516_v67_bibliothek_books.sql
\ir ../migrations/20261208_v149_library_books.sql
\ir ../migrations/20261208_v149_library_books.sql
SET ROLE anon;
DO $$ BEGIN
  ASSERT (SELECT count(*) FROM public.bibliothek_books) = 24, '24 Werke';
  ASSERT (SELECT count(DISTINCT category) FROM public.bibliothek_books) = 6, '6 Kategorien';
  ASSERT NOT EXISTS (SELECT 1 FROM public.bibliothek_books GROUP BY category HAVING count(*) <> 4), 'je 4';
END $$;
