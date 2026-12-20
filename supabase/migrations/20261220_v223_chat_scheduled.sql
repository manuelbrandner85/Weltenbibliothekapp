-- Chat messages a member planned for later. The server sends them, so they
-- also go out when the app is closed. Only the server reads and writes here.
-- Safe to run again.
CREATE TABLE IF NOT EXISTS public.chat_scheduled (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL,
  room_id text NOT NULL CHECK (char_length(room_id) <= 120),
  username text NOT NULL,
  avatar_url text,
  avatar_emoji text,
  message text NOT NULL CHECK (char_length(message) BETWEEN 1 AND 4000),
  send_at timestamptz NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS chat_scheduled_due ON public.chat_scheduled (send_at);
CREATE INDEX IF NOT EXISTS chat_scheduled_user ON public.chat_scheduled (user_id);
ALTER TABLE public.chat_scheduled ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.chat_scheduled FROM PUBLIC, anon, authenticated;
GRANT SELECT, INSERT, DELETE ON public.chat_scheduled TO service_role;
