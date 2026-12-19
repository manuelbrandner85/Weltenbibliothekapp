-- Podcast episodes made on Wondercraft and uploaded by an admin. The MP3
-- files live in a public storage bucket; only the worker (service role)
-- writes to it. Idempotent: re-run on every main push.
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES ('podcast', 'podcast', true, 26214400, ARRAY['audio/mpeg'])
ON CONFLICT (id) DO UPDATE SET public = true,
    file_size_limit = 26214400,
    allowed_mime_types = ARRAY['audio/mpeg'];

-- Cover picture per episode: the AI suggests cover_candidate, the admin
-- confirms it into cover_url. Users only see cover_url.
ALTER TABLE public.podcast_episodes ADD COLUMN IF NOT EXISTS cover_url text;
ALTER TABLE public.podcast_episodes ADD COLUMN IF NOT EXISTS cover_candidate text;
GRANT SELECT (cover_url) ON public.podcast_episodes TO anon, authenticated;
