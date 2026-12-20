-- Admin area (v221): old warning table, planned articles, article counter.
-- Runs in GitHub Actions against an empty test database.
\set ON_ERROR_STOP on
DO $$ BEGIN
  CREATE ROLE anon; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN
  CREATE ROLE authenticated; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN
  CREATE ROLE service_role; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
CREATE TABLE public.admin_warnings (id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL, admin_id uuid NOT NULL, admin_username text NOT NULL,
  reason text NOT NULL, created_at timestamptz DEFAULT now());
CREATE TABLE public.articles (id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  title text NOT NULL, is_published boolean DEFAULT true);
CREATE FUNCTION public.boom() RETURNS trigger LANGUAGE plpgsql AS $$ BEGIN RAISE EXCEPTION 'old trigger'; END $$;
CREATE TRIGGER tr_three_strike_auto_ban AFTER INSERT ON public.admin_warnings
  FOR EACH ROW EXECUTE FUNCTION public.boom();
\i supabase/migrations/20261220_v221_dashboard.sql
\i supabase/migrations/20261220_v221_dashboard.sql
INSERT INTO admin_warnings (user_id, username, warned_by, reason)
  VALUES (gen_random_uuid(), 'Mia', 'Mod', 'Spam');
INSERT INTO articles (title, is_published) VALUES ('Offen', true), ('Entwurf', false);
SET ROLE anon;
SELECT public.article_opened(id) FROM (VALUES (1)) v(x), LATERAL (SELECT NULL::uuid AS id) a;
RESET ROLE;
SELECT public.article_opened(id) FROM articles;
DO $$
BEGIN
  ASSERT (SELECT view_count FROM articles WHERE title = 'Offen') = 1, 'opened once';
  ASSERT (SELECT view_count FROM articles WHERE title = 'Entwurf') = 0, 'drafts are not counted';
END $$;
SELECT 'dashboard ok';
