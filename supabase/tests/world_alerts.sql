-- Article alerts (v204): all four worlds can be subscribed and announced.
-- Runs in GitHub Actions against an empty test database.
\set ON_ERROR_STOP on
DO $$ BEGIN CREATE ROLE anon; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE ROLE authenticated; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE ROLE service_role; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
CREATE TABLE public.world_subscriptions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL,
  world text NOT NULL CHECK (world IN ('materie', 'energie')),
  created_at timestamptz DEFAULT now(),
  UNIQUE (user_id, world));
CREATE TABLE public.articles (id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid, world text, title text, is_published boolean DEFAULT false);
CREATE TABLE public.sent (uid uuid, title text, body text);
CREATE FUNCTION public.fn_insert_notification_both(p_uid uuid, p_type text,
  p_title text, p_body text, p_data jsonb) RETURNS void LANGUAGE sql
  AS $$ INSERT INTO public.sent VALUES (p_uid, p_title, p_body) $$;
\i supabase/migrations/20261219_v204_world_alerts_all_worlds.sql
CREATE TRIGGER on_article_published AFTER INSERT OR UPDATE ON public.articles
  FOR EACH ROW EXECUTE FUNCTION fn_notify_new_article();

INSERT INTO world_subscriptions (user_id, world) VALUES
  ('00000000-0000-0000-0000-0000000000a1', 'vorhang'),
  ('00000000-0000-0000-0000-0000000000a1', 'ursprung'),
  ('00000000-0000-0000-0000-0000000000a2', 'materie');

DO $$
BEGIN
  BEGIN
    INSERT INTO world_subscriptions (user_id, world)
      VALUES ('00000000-0000-0000-0000-0000000000a3', 'mond');
    RAISE EXCEPTION 'unknown world must be refused';
  EXCEPTION WHEN check_violation THEN NULL;
  END;
END $$;

INSERT INTO articles (world, title, is_published) VALUES ('vorhang', 'Symbole', true);
INSERT INTO articles (world, title, is_published) VALUES ('ursprung', 'Göbekli Tepe', false);

DO $$
BEGIN
  ASSERT (SELECT count(*) FROM sent) = 1, 'only the published article is announced';
  ASSERT (SELECT title FROM sent) = '📰 Neuer Artikel · Vorhang', 'world name in title';
  UPDATE articles SET is_published = true WHERE world = 'ursprung';
  ASSERT (SELECT count(*) FROM sent WHERE title LIKE '%Ursprung') = 1, 'ursprung announced';
END $$;
SELECT 'world_alerts ok';
