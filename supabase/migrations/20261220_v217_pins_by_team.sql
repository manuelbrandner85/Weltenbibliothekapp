-- Pinned chat messages are written by the worker (POST /api/moderation/pin).
-- Reading stays open for everybody. Safe to run again.
ALTER TABLE public.pinned_messages ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS pinned_write ON public.pinned_messages;
DROP POLICY IF EXISTS pinned_read ON public.pinned_messages;
CREATE POLICY pinned_read ON public.pinned_messages FOR SELECT USING (true);
