-- v250: a call whose app was closed or crashed stayed "running" for ever. It
-- could not be removed from the list, and its people counted as busy for
-- everybody else. Now every open app reports in (call_state, every two
-- seconds), and a member who is silent for too long has left.
-- Runs again on every push, so everything here can be repeated.

ALTER TABLE public.call_members ADD COLUMN IF NOT EXISTS seen_at timestamptz;
ALTER TABLE public.call_members ADD COLUMN IF NOT EXISTS hidden_at timestamptz;

-- Called again: a fresh start in the same call. Picking up is a sign of life.
CREATE OR REPLACE FUNCTION public.call_member_changed() RETURNS trigger
LANGUAGE plpgsql SET search_path = '' AS $$
BEGIN
  IF NEW.state = 'ringing' THEN
    NEW.seen_at := NULL;
    NEW.hidden_at := NULL;
  ELSIF NEW.state = 'accepted' THEN
    NEW.seen_at := now();
  END IF;
  RETURN NEW;
END $$;
DROP TRIGGER IF EXISTS call_member_changed ON public.call_members;
CREATE TRIGGER call_member_changed BEFORE UPDATE OF state ON public.call_members
  FOR EACH ROW EXECUTE FUNCTION public.call_member_changed();

-- Ringing that lasted too long becomes "missed", somebody silent for half an
-- hour has left, and a call nobody is in any more ends.
CREATE OR REPLACE FUNCTION public.call_tidy(p_call uuid) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  UPDATE call_members SET state = 'missed', left_at = now()
    WHERE call_id = p_call AND state = 'ringing'
      AND invited_at < now() - make_interval(secs => call_ring_seconds());
  UPDATE call_members
     SET state = 'left', left_at = GREATEST(seen_at, joined_at, invited_at)
    WHERE call_id = p_call AND state IN ('calling', 'accepted')
      AND GREATEST(seen_at, joined_at, invited_at) < now() - interval '30 minutes';
  -- Ended: nobody rings any more and fewer than two people are (or were
  -- about to be) in the room.
  UPDATE calls c SET status = 'ended', ended_at = COALESCE(c.ended_at,
      (SELECT max(m.left_at) FROM call_members m WHERE m.call_id = c.id), now())
    WHERE c.id = p_call AND c.status <> 'ended'
      AND NOT EXISTS (SELECT 1 FROM call_members m WHERE m.call_id = c.id AND m.state = 'ringing')
      AND (SELECT count(*) FROM call_members m
             WHERE m.call_id = c.id AND m.state IN ('calling', 'accepted')) < 2;
  UPDATE call_members SET state = 'left', left_at = COALESCE(left_at, now())
    WHERE call_id = p_call AND state IN ('calling', 'accepted')
      AND EXISTS (SELECT 1 FROM calls c WHERE c.id = p_call AND c.status = 'ended');
END $$;

-- Tidies every open call these people are in. Before a call starts this
-- frees whoever only looks busy; before the list is read it closes old calls.
CREATE OR REPLACE FUNCTION public.call_tidy_people(p_ids uuid[]) RETURNS integer
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_call uuid;
  v_n integer := 0;
BEGIN
  FOR v_call IN
    SELECT DISTINCT c.id FROM calls c JOIN call_members m ON m.call_id = c.id
     WHERE m.profile_id = ANY(COALESCE(p_ids, '{}')) AND c.status <> 'ended' LIMIT 50
  LOOP
    PERFORM call_tidy(v_call);
    v_n := v_n + 1;
  END LOOP;
  RETURN v_n;
END $$;

-- One call for one member. Asking for it is the sign that the app is still
-- in the call; written down at most every 20 seconds.
CREATE OR REPLACE FUNCTION public.call_state(p_me uuid, p_call uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  UPDATE call_members SET seen_at = now()
   WHERE call_id = p_call AND profile_id = p_me AND state IN ('calling', 'accepted')
     AND (seen_at IS NULL OR seen_at < now() - interval '20 seconds');
  PERFORM call_tidy(p_call);
  RETURN call_view(p_me, p_call);
END $$;

-- Remove one call from my own log (the others keep theirs). Only a call this
-- person is really in right now stays: reported in within the last minute.
-- The line is only hidden: everybody still sees who was in the call, and a
-- call of three never looks like a call of two. When all have removed it, it
-- is deleted.
CREATE OR REPLACE FUNCTION public.call_forget(p_me uuid, p_call uuid)
RETURNS boolean LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_gone integer;
BEGIN
  PERFORM call_tidy(p_call);
  UPDATE call_members m
     SET hidden_at = now(),
         left_at = CASE WHEN m.state IN ('calling', 'accepted')
                        THEN GREATEST(m.seen_at, m.joined_at, m.invited_at) ELSE m.left_at END,
         state = CASE WHEN m.state IN ('calling', 'accepted') THEN 'left' ELSE m.state END
   WHERE m.call_id = p_call AND m.profile_id = p_me AND m.hidden_at IS NULL
     AND (m.state NOT IN ('calling', 'ringing', 'accepted')
          OR (m.state <> 'ringing'
              AND GREATEST(m.seen_at, m.joined_at, m.invited_at) < now() - interval '1 minute'));
  GET DIAGNOSTICS v_gone = ROW_COUNT;
  PERFORM call_tidy(p_call);
  DELETE FROM calls c WHERE c.id = p_call
     AND c.status = 'ended'
     AND NOT EXISTS (SELECT 1 FROM call_members m WHERE m.call_id = c.id AND m.hidden_at IS NULL);
  RETURN v_gone > 0;
END $$;

-- Empty my own call log in one step, with the same rule.
CREATE OR REPLACE FUNCTION public.call_forget_all(p_me uuid)
RETURNS integer LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_call uuid;
  v_n integer := 0;
BEGIN
  FOR v_call IN SELECT m.call_id FROM call_members m
                 WHERE m.profile_id = p_me AND m.hidden_at IS NULL LOOP
    IF call_forget(p_me, v_call) THEN v_n := v_n + 1; END IF;
  END LOOP;
  RETURN v_n;
END $$;

DO $$
DECLARE f text;
BEGIN
  FOREACH f IN ARRAY ARRAY['call_member_changed()', 'call_tidy(uuid)', 'call_tidy_people(uuid[])', 'call_state(uuid, uuid)',
                           'call_forget(uuid, uuid)', 'call_forget_all(uuid)'] LOOP
    EXECUTE format('REVOKE ALL ON FUNCTION public.%s FROM PUBLIC, anon, authenticated', f);
    EXECUTE format('GRANT EXECUTE ON FUNCTION public.%s TO service_role', f);
  END LOOP;
END $$;

-- Close what is stuck today.
DO $$
DECLARE v_call uuid;
BEGIN
  FOR v_call IN SELECT id FROM public.calls WHERE status <> 'ended' LOOP
    PERFORM public.call_tidy(v_call);
  END LOOP;
END $$;

-- "Nicht stören": the server has always respected dnd_until, but nobody could
-- set it. Everybody may set it on their own row (policy user_push_pref_self).
DO $$ BEGIN
  IF to_regclass('public.user_push_preferences') IS NOT NULL THEN
    GRANT INSERT (dnd_until), UPDATE (dnd_until) ON public.user_push_preferences TO authenticated;
  END IF;
END $$;
