-- Articles (v219): all four worlds, short text, highlight, publish date.
-- Runs in GitHub Actions against an empty test database.
\set ON_ERROR_STOP on
CREATE TABLE public.articles (id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  title text NOT NULL, world text CHECK (world IN ('materie', 'energie')),
  is_published boolean DEFAULT true, created_at timestamptz DEFAULT now());
INSERT INTO articles (title, world, created_at)
  VALUES ('Alt', 'materie', '2026-06-07T20:03:00Z');
\i supabase/migrations/20261220_v219_articles_publish.sql
\i supabase/migrations/20261220_v219_articles_publish.sql
INSERT INTO articles (title, world, excerpt, is_featured)
  VALUES ('Symbole', 'vorhang', 'Kurz', true), ('Herkunft', 'ursprung', NULL, false);

DO $$
BEGIN
  ASSERT (SELECT published_at FROM articles WHERE title = 'Alt') = '2026-06-07T20:03:00Z', 'old date kept';
  BEGIN
    INSERT INTO articles (title, world) VALUES ('X', 'mond');
    RAISE EXCEPTION 'unknown world must be refused';
  EXCEPTION WHEN check_violation THEN NULL;
  END;
END $$;
SELECT 'articles ok';
