-- Articles made in the admin area: short text, highlight and all four worlds.
-- Safe to run again.
ALTER TABLE public.articles ADD COLUMN IF NOT EXISTS excerpt TEXT;
ALTER TABLE public.articles ADD COLUMN IF NOT EXISTS is_featured BOOLEAN NOT NULL DEFAULT FALSE;
ALTER TABLE public.articles ADD COLUMN IF NOT EXISTS published_at TIMESTAMPTZ;

DO $$
DECLARE c RECORD;
BEGIN
  FOR c IN
    SELECT conname FROM pg_constraint
     WHERE conrelid = 'public.articles'::regclass AND contype = 'c'
       AND pg_get_constraintdef(oid) ILIKE '%world%'
  LOOP
    EXECUTE format('ALTER TABLE public.articles DROP CONSTRAINT %I', c.conname);
  END LOOP;
END $$;
ALTER TABLE public.articles ADD CONSTRAINT articles_world_check
  CHECK (world IN ('materie', 'energie', 'vorhang', 'ursprung')) NOT VALID;

UPDATE public.articles SET published_at = created_at
 WHERE is_published AND published_at IS NULL;

NOTIFY pgrst, 'reload schema';
