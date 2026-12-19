-- v196: recordings of live rooms and the moments marked during a live.
--
-- live_recordings is written only by the worker (service role) when the
-- LiveKit egress reports a finished file (webhook "egress_ended"). Members
-- read the list; nobody writes from the app. The replay list in the app
-- stays hidden while the table is empty.
--
-- live_moments: the leader marks a moment ("Moment merken") through the
-- worker, which checks the live token. The worker copies the moments that
-- fall into a recording into its highlights. No client access at all.

CREATE TABLE IF NOT EXISTS public.live_recordings (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  egress_id text NOT NULL UNIQUE CHECK (char_length(egress_id) BETWEEN 1 AND 120),
  room_name text NOT NULL CHECK (char_length(room_name) BETWEEN 1 AND 200),
  world text NOT NULL DEFAULT '' CHECK (world IN ('', 'materie', 'energie', 'ursprung', 'vorhang')),
  title text NOT NULL DEFAULT '' CHECK (char_length(title) <= 120),
  host_name text NOT NULL DEFAULT '' CHECK (char_length(host_name) <= 80),
  host_avatar_url text CHECK (host_avatar_url IS NULL OR host_avatar_url ~ '^https://'),
  started_at timestamptz NOT NULL DEFAULT now(),
  ended_at timestamptz,
  duration_sec integer NOT NULL DEFAULT 0 CHECK (duration_sec >= 0),
  participant_count integer NOT NULL DEFAULT 0 CHECK (participant_count >= 0),
  recording_url text NOT NULL CHECK (recording_url ~ '^https://'),
  transcript_url text CHECK (transcript_url IS NULL OR transcript_url ~ '^https://'),
  thumbnail_url text CHECK (thumbnail_url IS NULL OR thumbnail_url ~ '^https://'),
  highlights jsonb NOT NULL DEFAULT '[]'::jsonb CHECK (jsonb_typeof(highlights) = 'array'),
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS live_recordings_world_new
  ON public.live_recordings (world, started_at DESC);

ALTER TABLE public.live_recordings ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.live_recordings FROM anon, authenticated;
GRANT SELECT ON public.live_recordings TO authenticated;
GRANT ALL ON public.live_recordings TO service_role;

DROP POLICY IF EXISTS live_recordings_read ON public.live_recordings;
CREATE POLICY live_recordings_read ON public.live_recordings
  FOR SELECT TO authenticated USING (true);

CREATE TABLE IF NOT EXISTS public.live_moments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  room_name text NOT NULL CHECK (char_length(room_name) BETWEEN 1 AND 200),
  at timestamptz NOT NULL DEFAULT now(),
  label text NOT NULL CHECK (char_length(label) BETWEEN 1 AND 80),
  by_identity text NOT NULL CHECK (char_length(by_identity) BETWEEN 1 AND 200)
);
CREATE INDEX IF NOT EXISTS live_moments_room_at ON public.live_moments (room_name, at);

ALTER TABLE public.live_moments ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.live_moments FROM anon, authenticated;
GRANT ALL ON public.live_moments TO service_role;
-- No policy for anon/authenticated: only the worker reads and writes.
