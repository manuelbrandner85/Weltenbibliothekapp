-- Admin area: warnings readable again, planned articles, picture credits.
-- Safe to run again.

-- Two older versions of this table exist; the worker writes and reads these.
ALTER TABLE public.admin_warnings ADD COLUMN IF NOT EXISTS username TEXT;
ALTER TABLE public.admin_warnings ADD COLUMN IF NOT EXISTS warned_by TEXT;
DO $$
DECLARE c TEXT;
BEGIN
  FOREACH c IN ARRAY ARRAY['username', 'admin_id', 'admin_username'] LOOP
    IF EXISTS (SELECT 1 FROM information_schema.columns
                WHERE table_schema = 'public' AND table_name = 'admin_warnings' AND column_name = c) THEN
      EXECUTE format('ALTER TABLE public.admin_warnings ALTER COLUMN %I DROP NOT NULL', c);
    END IF;
  END LOOP;
END $$;
-- The worker takes the steps after a warning (and tells the person). The old
-- trigger did the same a second time, without an end date.
DROP TRIGGER IF EXISTS tr_three_strike_auto_ban ON public.admin_warnings;

ALTER TABLE public.articles ADD COLUMN IF NOT EXISTS image_url TEXT;
ALTER TABLE public.articles ADD COLUMN IF NOT EXISTS image_credit TEXT;
ALTER TABLE public.articles ADD COLUMN IF NOT EXISTS publish_at TIMESTAMPTZ;
CREATE INDEX IF NOT EXISTS idx_articles_publish_at ON public.articles (publish_at)
  WHERE publish_at IS NOT NULL;

-- How often an article was opened. One call per opening, only public ones.
ALTER TABLE public.articles ADD COLUMN IF NOT EXISTS view_count INTEGER NOT NULL DEFAULT 0;
CREATE OR REPLACE FUNCTION public.article_opened(p_id UUID)
RETURNS VOID LANGUAGE sql SECURITY DEFINER SET search_path = '' AS $$
  UPDATE public.articles SET view_count = COALESCE(view_count, 0) + 1
   WHERE id = p_id AND is_published;
$$;
REVOKE ALL ON FUNCTION public.article_opened(UUID) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.article_opened(UUID) TO anon, authenticated, service_role;

NOTIFY pgrst, 'reload schema';
