-- Podcast: private storage for the owner's own voice (Manuel / Trendonix).
-- Holds the recording (eigen.wav) and the spoken samples (probe-NAME.mp3).
-- Not public and no policies: only the service role (worker, GitHub runner)
-- can read or write it. Repeatable.
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES ('stimmen', 'stimmen', false, 20971520, ARRAY['audio/wav', 'audio/x-wav', 'audio/mpeg'])
ON CONFLICT (id) DO UPDATE SET public = false, file_size_limit = 20971520,
  allowed_mime_types = ARRAY['audio/wav', 'audio/x-wav', 'audio/mpeg'];
