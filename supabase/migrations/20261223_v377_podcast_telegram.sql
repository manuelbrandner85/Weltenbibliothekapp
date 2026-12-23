-- v377: episodes taken over from the Telegram podcast channel. Each keeps
-- the id of its channel post so a re-import updates instead of duplicating;
-- the series cover pictures live in the same public bucket.
ALTER TABLE public.podcast_episodes ADD COLUMN IF NOT EXISTS telegram_id bigint;
CREATE UNIQUE INDEX IF NOT EXISTS podcast_episodes_telegram_idx
  ON public.podcast_episodes (telegram_id, world);
UPDATE storage.buckets
   SET allowed_mime_types = ARRAY['audio/mpeg', 'image/jpeg']
 WHERE id = 'podcast';
