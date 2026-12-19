-- v192: Chat reports are really stored, one admin queue for all reports,
-- and chat message numbers that survive the 6 h chat cleanup.
-- Idempotent: runs again on every push.

-- 1. Reported chat messages (first made in v87/v103). A copy of the text
--    is kept, because the chat deletes its messages after 6 hours.
CREATE TABLE IF NOT EXISTS public.reported_messages (
  id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  message_id      text NOT NULL,
  room_id         text,
  reporter_id     text NOT NULL,
  reporter_name   text,
  target_user     text,
  reason          text NOT NULL DEFAULT 'other',
  notes           text,
  status          text NOT NULL DEFAULT 'open'
                    CHECK (status IN ('open', 'reviewed', 'dismissed', 'actioned')),
  reviewed_by     text,
  reviewed_at     timestamptz,
  created_at      timestamptz NOT NULL DEFAULT now()
);
ALTER TABLE public.reported_messages ADD COLUMN IF NOT EXISTS world text;
ALTER TABLE public.reported_messages ADD COLUMN IF NOT EXISTS content_snapshot text;
ALTER TABLE public.reported_messages ADD COLUMN IF NOT EXISTS author_id text;
ALTER TABLE public.reported_messages ADD COLUMN IF NOT EXISTS message_created_at timestamptz;
ALTER TABLE public.reported_messages ADD COLUMN IF NOT EXISTS resolution_note text;
CREATE INDEX IF NOT EXISTS reported_messages_status_time
  ON public.reported_messages (status, created_at DESC);
CREATE INDEX IF NOT EXISTS reported_messages_message
  ON public.reported_messages (message_id, reporter_id);
ALTER TABLE public.reported_messages ENABLE ROW LEVEL SECURITY;
GRANT ALL ON public.reported_messages TO service_role;

-- 2. Reported community posts (first made in v103/v174).
CREATE TABLE IF NOT EXISTS public.reported_posts (
  id               uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  post_id          text NOT NULL,
  reporter_id      text NOT NULL,
  reporter_name    text,
  author_username  text,
  reason           text NOT NULL DEFAULT 'other',
  notes            text,
  status           text NOT NULL DEFAULT 'open'
                     CHECK (status IN ('open', 'reviewed', 'dismissed', 'actioned')),
  reviewed_by      text,
  reviewed_at      timestamptz,
  created_at       timestamptz NOT NULL DEFAULT now()
);
ALTER TABLE public.reported_posts ADD COLUMN IF NOT EXISTS resolution_note text;
CREATE INDEX IF NOT EXISTS reported_posts_status
  ON public.reported_posts (status, created_at DESC);
ALTER TABLE public.reported_posts ENABLE ROW LEVEL SECURITY;
GRANT ALL ON public.reported_posts TO service_role;
-- Members may report a post as themselves; staff work through the worker.
DROP POLICY IF EXISTS reported_posts_report ON public.reported_posts;
CREATE POLICY reported_posts_report ON public.reported_posts FOR INSERT TO authenticated
  WITH CHECK (reporter_id = (SELECT auth.uid())::text);
GRANT INSERT (post_id, reporter_id, reporter_name, author_username, reason, notes)
  ON public.reported_posts TO authenticated;

-- 3. Chat messages per day and world. Kept for good, unlike chat_messages.
--    Only the worker (service role) reads it.
CREATE TABLE IF NOT EXISTS public.chat_message_counts (
  day       date NOT NULL,
  world     text NOT NULL,
  messages  integer NOT NULL DEFAULT 0,
  PRIMARY KEY (day, world)
);
ALTER TABLE public.chat_message_counts ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.chat_message_counts FROM anon, authenticated;
GRANT ALL ON public.chat_message_counts TO service_role;

-- Count the messages still in the chat once, before the trigger exists.
INSERT INTO public.chat_message_counts (day, world, messages)
SELECT (m.created_at AT TIME ZONE 'Europe/Berlin')::date,
       COALESCE(NULLIF(r.world, ''), 'unbekannt'),
       count(*)
FROM public.chat_messages m
LEFT JOIN public.chat_rooms r ON r.id = m.room_id
WHERE NOT EXISTS (SELECT 1 FROM public.chat_message_counts)
  AND m.created_at IS NOT NULL
  AND COALESCE(to_jsonb(m) ->> 'message_type', 'text') <> 'system'
GROUP BY 1, 2
ON CONFLICT (day, world) DO NOTHING;

CREATE OR REPLACE FUNCTION public.count_chat_message() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  w text;
BEGIN
  IF COALESCE(to_jsonb(NEW) ->> 'message_type', 'text') = 'system' THEN
    RETURN NULL;
  END IF;
  BEGIN
    SELECT r.world INTO w FROM public.chat_rooms r WHERE r.id = NEW.room_id;
    INSERT INTO public.chat_message_counts AS c (day, world, messages)
    VALUES ((now() AT TIME ZONE 'Europe/Berlin')::date, COALESCE(NULLIF(w, ''), 'unbekannt'), 1)
    ON CONFLICT (day, world) DO UPDATE SET messages = c.messages + 1;
  EXCEPTION WHEN OTHERS THEN
    -- Counting must never stop a chat message.
    NULL;
  END;
  RETURN NULL;
END $$;

DROP TRIGGER IF EXISTS count_chat_message ON public.chat_messages;
CREATE TRIGGER count_chat_message AFTER INSERT ON public.chat_messages
  FOR EACH ROW EXECUTE FUNCTION public.count_chat_message();
