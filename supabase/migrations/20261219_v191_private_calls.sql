-- v191: Private calls like a phone call (ring, answer, add a person, call log).
-- Idempotent. Only the worker (service role) calls these functions; it
-- verifies who is calling and sends the pushes.

CREATE TABLE IF NOT EXISTS public.calls (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  room_name text NOT NULL UNIQUE,
  created_by uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  video boolean NOT NULL DEFAULT false,
  status text NOT NULL DEFAULT 'ringing' CHECK (status IN ('ringing', 'active', 'ended')),
  created_at timestamptz NOT NULL DEFAULT now(),
  answered_at timestamptz,
  ended_at timestamptz
);

CREATE TABLE IF NOT EXISTS public.call_members (
  call_id uuid NOT NULL REFERENCES public.calls(id) ON DELETE CASCADE,
  profile_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  invited_by uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  state text NOT NULL CHECK (state IN ('calling', 'ringing', 'accepted', 'declined', 'missed', 'busy', 'left')),
  invited_at timestamptz NOT NULL DEFAULT now(),
  joined_at timestamptz,
  left_at timestamptz,
  PRIMARY KEY (call_id, profile_id)
);
-- Last sign of life of the app, and "removed from my own list" (see v250).
ALTER TABLE public.call_members ADD COLUMN IF NOT EXISTS seen_at timestamptz;
ALTER TABLE public.call_members ADD COLUMN IF NOT EXISTS hidden_at timestamptz;
CREATE INDEX IF NOT EXISTS call_members_profile_idx ON public.call_members (profile_id, invited_at DESC);

ALTER TABLE public.calls ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.call_members ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.calls FROM anon, authenticated;
REVOKE ALL ON public.call_members FROM anon, authenticated;

-- How long a phone rings before the call counts as missed.
CREATE OR REPLACE FUNCTION public.call_ring_seconds() RETURNS integer
LANGUAGE sql IMMUTABLE AS $$ SELECT 45 $$;

-- Ringing that lasted too long becomes "missed"; a call nobody is in any
-- more ends.
CREATE OR REPLACE FUNCTION public.call_tidy(p_call uuid) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  UPDATE call_members SET state = 'missed', left_at = now()
    WHERE call_id = p_call AND state = 'ringing'
      AND invited_at < now() - make_interval(secs => call_ring_seconds());
  -- Ended: nobody rings any more and fewer than two people are (or were
  -- about to be) in the room.
  UPDATE calls c SET status = 'ended', ended_at = COALESCE(c.ended_at, now())
    WHERE c.id = p_call AND c.status <> 'ended'
      AND NOT EXISTS (SELECT 1 FROM call_members m WHERE m.call_id = c.id AND m.state = 'ringing')
      AND (SELECT count(*) FROM call_members m
             WHERE m.call_id = c.id AND m.state IN ('calling', 'accepted')) < 2;
  UPDATE call_members SET state = 'left', left_at = COALESCE(left_at, now())
    WHERE call_id = p_call AND state IN ('calling', 'accepted')
      AND EXISTS (SELECT 1 FROM calls c WHERE c.id = p_call AND c.status = 'ended');
END $$;

-- Who may be called: an existing profile that is not banned.
CREATE OR REPLACE FUNCTION public.call_person(p_id uuid) RETURNS jsonb
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT jsonb_build_object('id', p.id, 'name', COALESCE(NULLIF(p.username, ''), 'Mitglied'),
                            'avatar', p.avatar_url)
    FROM profiles p
   WHERE p.id = p_id AND NOT COALESCE(p.is_banned, false)
$$;

-- Everything the app shows about one call, for one of its members.
CREATE OR REPLACE FUNCTION public.call_view(p_me uuid, p_call uuid) RETURNS jsonb
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT jsonb_build_object(
      'id', c.id, 'room_name', c.room_name, 'video', c.video, 'status', c.status,
      'created_by', c.created_by, 'created_at', c.created_at, 'answered_at', c.answered_at,
      'ended_at', c.ended_at,
      'members', COALESCE((
        SELECT jsonb_agg(jsonb_build_object(
                 'id', m.profile_id, 'state', m.state,
                 'name', COALESCE(NULLIF(p.username, ''), 'Mitglied'), 'avatar', p.avatar_url)
               ORDER BY m.invited_at)
          FROM call_members m JOIN profiles p ON p.id = m.profile_id
         WHERE m.call_id = c.id), '[]'::jsonb))
    FROM calls c
   WHERE c.id = p_call
     AND EXISTS (SELECT 1 FROM call_members m WHERE m.call_id = c.id AND m.profile_id = p_me)
$$;

-- Start a call. Returns the call, or {error}.
CREATE OR REPLACE FUNCTION public.call_start(p_me uuid, p_targets uuid[], p_video boolean)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_call uuid;
  v_targets uuid[];
BEGIN
  -- Moderation is checked for the caller only, so a call never tells
  -- anyone how another member is moderated.
  IF call_person(p_me) IS NULL OR public.member_blocked(p_me, true) THEN
    RETURN jsonb_build_object('error', 'Dein Profil kann gerade nicht anrufen.');
  END IF;
  SELECT array_agg(DISTINCT t) INTO v_targets
    FROM unnest(COALESCE(p_targets, '{}')) t
   WHERE t <> p_me AND call_person(t) IS NOT NULL;
  IF v_targets IS NULL OR array_length(v_targets, 1) IS NULL THEN
    RETURN jsonb_build_object('error', 'Diese Person kann nicht angerufen werden.');
  END IF;
  IF array_length(v_targets, 1) > 7 THEN
    RETURN jsonb_build_object('error', 'Höchstens 8 Personen in einem Anruf.');
  END IF;
  INSERT INTO calls (room_name, created_by, video)
    VALUES ('call_' || replace(gen_random_uuid()::text, '-', ''), p_me, COALESCE(p_video, false))
    RETURNING id INTO v_call;
  INSERT INTO call_members (call_id, profile_id, invited_by, state, joined_at)
    VALUES (v_call, p_me, NULL, 'calling', now());
  -- Somebody already in another call that is still going gets "busy".
  INSERT INTO call_members (call_id, profile_id, invited_by, state, left_at)
    SELECT v_call, t, p_me,
           CASE WHEN EXISTS (
             SELECT 1 FROM call_members m JOIN calls c ON c.id = m.call_id
              WHERE m.profile_id = t AND c.status <> 'ended' AND c.id <> v_call
                AND m.state IN ('calling', 'accepted')) THEN 'busy' ELSE 'ringing' END,
           NULL
      FROM unnest(v_targets) t;
  UPDATE call_members SET left_at = now() WHERE call_id = v_call AND state = 'busy';
  PERFORM call_tidy(v_call);
  RETURN call_view(p_me, v_call);
END $$;

-- Add people to a running call. Only someone who is in the call may.
CREATE OR REPLACE FUNCTION public.call_invite(p_me uuid, p_call uuid, p_targets uuid[])
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_count integer;
  v_new uuid[];
BEGIN
  PERFORM call_tidy(p_call);
  IF NOT EXISTS (SELECT 1 FROM call_members m JOIN calls c ON c.id = m.call_id
                  WHERE m.call_id = p_call AND m.profile_id = p_me
                    AND m.state IN ('calling', 'accepted') AND c.status <> 'ended') THEN
    RETURN jsonb_build_object('error', 'Der Anruf ist schon beendet.');
  END IF;
  IF public.member_blocked(p_me, true) THEN
    RETURN jsonb_build_object('error', 'Dein Profil kann gerade nicht anrufen.');
  END IF;
  -- New people, and people who were in the call before but are not now.
  SELECT array_agg(DISTINCT t) INTO v_new
    FROM unnest(COALESCE(p_targets, '{}')) t
   WHERE t <> p_me AND call_person(t) IS NOT NULL
     AND NOT EXISTS (SELECT 1 FROM call_members m WHERE m.call_id = p_call AND m.profile_id = t
                        AND m.state IN ('calling', 'ringing', 'accepted'));
  IF v_new IS NULL OR array_length(v_new, 1) IS NULL THEN
    RETURN jsonb_build_object('error', 'Diese Person ist schon im Anruf oder nicht erreichbar.');
  END IF;
  SELECT count(*) INTO v_count FROM call_members
   WHERE call_id = p_call AND state IN ('calling', 'ringing', 'accepted');
  IF v_count + array_length(v_new, 1) > 8 THEN
    RETURN jsonb_build_object('error', 'Höchstens 8 Personen in einem Anruf.');
  END IF;
  INSERT INTO call_members AS m (call_id, profile_id, invited_by, state, invited_at)
    SELECT p_call, t,  p_me, 'ringing', now() FROM unnest(v_new) t
    ON CONFLICT (call_id, profile_id) DO UPDATE
      SET state = 'ringing', invited_by = p_me, invited_at = now(), left_at = NULL;
  RETURN call_view(p_me, p_call) || jsonb_build_object('added', to_jsonb(v_new));
END $$;

-- The called person answers: accept, decline or busy.
CREATE OR REPLACE FUNCTION public.call_answer(p_me uuid, p_call uuid, p_action text)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_state text;
BEGIN
  IF p_action NOT IN ('accept', 'decline', 'busy') THEN
    RETURN jsonb_build_object('error', 'Unbekannte Antwort.');
  END IF;
  PERFORM call_tidy(p_call);
  SELECT m.state INTO v_state FROM call_members m JOIN calls c ON c.id = m.call_id
   WHERE m.call_id = p_call AND m.profile_id = p_me AND c.status <> 'ended';
  IF v_state IS NULL OR v_state <> 'ringing' THEN
    RETURN jsonb_build_object('error', 'Der Anruf ist schon vorbei.');
  END IF;
  -- A member who may not talk right now can still decline, never join.
  IF p_action = 'accept' AND public.member_blocked(p_me, true) THEN
    RETURN jsonb_build_object('error', 'Dein Profil kann gerade keine Anrufe annehmen.');
  END IF;
  IF p_action = 'accept' THEN
    UPDATE call_members SET state = 'accepted', joined_at = now()
     WHERE call_id = p_call AND profile_id = p_me;
    UPDATE calls SET status = 'active', answered_at = COALESCE(answered_at, now())
     WHERE id = p_call;
  ELSE
    UPDATE call_members SET state = CASE WHEN p_action = 'busy' THEN 'busy' ELSE 'declined' END,
                            left_at = now()
     WHERE call_id = p_call AND profile_id = p_me;
  END IF;
  PERFORM call_tidy(p_call);
  RETURN call_view(p_me, p_call);
END $$;

-- Hang up. The person who started the call ends the ringing for the
-- others when nobody has answered yet. Returns the people whose phones
-- still ring and must stop.
CREATE OR REPLACE FUNCTION public.call_leave(p_me uuid, p_call uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_stop uuid[];
BEGIN
  IF NOT EXISTS (SELECT 1 FROM call_members WHERE call_id = p_call AND profile_id = p_me) THEN
    RETURN jsonb_build_object('error', 'Kein Anruf.');
  END IF;
  UPDATE call_members SET state = CASE WHEN state = 'ringing' THEN 'declined' ELSE 'left' END,
                          left_at = now()
   WHERE call_id = p_call AND profile_id = p_me AND state IN ('calling', 'ringing', 'accepted');
  -- Nobody left to talk to: whoever still rings has missed the call.
  IF (SELECT count(*) FROM call_members
       WHERE call_id = p_call AND state IN ('calling', 'accepted')) = 0 THEN
    SELECT array_agg(profile_id) INTO v_stop FROM call_members
     WHERE call_id = p_call AND state = 'ringing';
    UPDATE call_members SET state = 'missed', left_at = now()
     WHERE call_id = p_call AND state = 'ringing';
  END IF;
  PERFORM call_tidy(p_call);
  RETURN call_view(p_me, p_call) || jsonb_build_object('stop', COALESCE(to_jsonb(v_stop), '[]'::jsonb));
END $$;

-- One call for one member, after tidying.
CREATE OR REPLACE FUNCTION public.call_state(p_me uuid, p_call uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  PERFORM call_tidy(p_call);
  RETURN call_view(p_me, p_call);
END $$;

-- May this person enter the voice room of a call?
CREATE OR REPLACE FUNCTION public.call_may_join(p_me uuid, p_room text)
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT EXISTS (
    SELECT 1 FROM calls c JOIN call_members m ON m.call_id = c.id
     WHERE c.room_name = p_room AND c.status <> 'ended'
       AND m.profile_id = p_me AND m.state IN ('calling', 'accepted'))
     AND NOT public.member_blocked(p_me, true)
$$;

-- Call log: newest first, with the other people and how it went for me.
CREATE OR REPLACE FUNCTION public.call_history(p_me uuid, p_limit integer DEFAULT 60)
RETURNS jsonb LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT COALESCE(jsonb_agg(x ORDER BY (x->>'created_at') DESC), '[]'::jsonb) FROM (
    SELECT jsonb_build_object(
        'id', c.id, 'video', c.video, 'created_at', c.created_at,
        'answered_at', c.answered_at, 'ended_at', c.ended_at, 'status', c.status,
        'outgoing', me.invited_by IS NULL OR c.created_by = p_me,
        'my_state', me.state,
        'seconds', CASE WHEN me.joined_at IS NOT NULL AND c.answered_at IS NOT NULL
                        THEN GREATEST(0, EXTRACT(EPOCH FROM COALESCE(me.left_at, c.ended_at, now())
                                                  - GREATEST(me.joined_at, c.answered_at)))::int
                        ELSE 0 END,
        'others', COALESCE((
          SELECT jsonb_agg(jsonb_build_object('id', p.id,
                   'name', COALESCE(NULLIF(p.username, ''), 'Mitglied'), 'avatar', p.avatar_url,
                   'state', o.state) ORDER BY o.invited_at)
            FROM call_members o JOIN profiles p ON p.id = o.profile_id
           WHERE o.call_id = c.id AND o.profile_id <> p_me), '[]'::jsonb)) AS x
      FROM call_members me JOIN calls c ON c.id = me.call_id
     WHERE me.profile_id = p_me AND me.hidden_at IS NULL
     ORDER BY c.created_at DESC
     LIMIT LEAST(GREATEST(COALESCE(p_limit, 60), 1), 200)
  ) h
$$;

-- Remove one call from my own log (the others keep theirs).
CREATE OR REPLACE FUNCTION public.call_forget(p_me uuid, p_call uuid)
RETURNS boolean LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_gone integer;
BEGIN
  DELETE FROM call_members m USING calls c
   WHERE m.call_id = p_call AND m.profile_id = p_me AND c.id = m.call_id AND c.status = 'ended';
  GET DIAGNOSTICS v_gone = ROW_COUNT;
  DELETE FROM calls c WHERE c.id = p_call
     AND NOT EXISTS (SELECT 1 FROM call_members m WHERE m.call_id = c.id);
  RETURN v_gone > 0;
END $$;

-- People whose phone was not rung (ring limit): missed right away, so
-- nobody gets a "stop ringing" push for a ring that never came.
CREATE OR REPLACE FUNCTION public.call_mark_missed(p_call uuid, p_ids uuid[])
RETURNS void LANGUAGE sql SECURITY DEFINER SET search_path = public AS $$
  UPDATE call_members SET state = 'missed', left_at = now()
   WHERE call_id = p_call AND profile_id = ANY(COALESCE(p_ids, '{}')) AND state = 'ringing';
$$;

DO $$
DECLARE f text;
BEGIN
  FOREACH f IN ARRAY ARRAY[
    'call_tidy(uuid)', 'call_person(uuid)', 'call_view(uuid, uuid)',
    'call_start(uuid, uuid[], boolean)', 'call_invite(uuid, uuid, uuid[])',
    'call_answer(uuid, uuid, text)', 'call_leave(uuid, uuid)', 'call_state(uuid, uuid)',
    'call_may_join(uuid, text)', 'call_history(uuid, integer)', 'call_forget(uuid, uuid)',
    'call_mark_missed(uuid, uuid[])'] LOOP
    EXECUTE format('REVOKE ALL ON FUNCTION public.%s FROM PUBLIC, anon, authenticated', f);
    EXECUTE format('GRANT EXECUTE ON FUNCTION public.%s TO service_role', f);
  END LOOP;
END $$;
