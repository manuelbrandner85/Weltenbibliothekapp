-- Podcast: the app filters released episodes by status. With column grants
-- the filter column needs SELECT too, otherwise every query fails with
-- "permission denied". RLS still returns only status 'freigegeben'.
-- Repeatable.
GRANT SELECT (status) ON public.podcast_episodes TO anon, authenticated;
