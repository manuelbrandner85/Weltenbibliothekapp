-- v211: Limits for the summary after a private call.
-- Counts only how many sound pieces each person had transcribed and how many
-- summaries they asked for, per call. No sound and no text is stored.
-- Idempotent. Only the worker (service role) calls the function.

CREATE TABLE IF NOT EXISTS public.call_ai_usage (
  call_id uuid NOT NULL REFERENCES public.calls(id) ON DELETE CASCADE,
  profile_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  pieces integer NOT NULL DEFAULT 0,
  summaries integer NOT NULL DEFAULT 0,
  PRIMARY KEY (call_id, profile_id)
);

ALTER TABLE public.call_ai_usage ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.call_ai_usage FROM anon, authenticated;

-- Takes one use of p_kind ('piece' or 'summary') for p_me in p_call.
-- 'ok': allowed and counted. 'forbidden': not a connected call of two with
-- p_me in it. 'window': the call is not in the right phase (pieces only
-- while it runs, the summary only up to ten minutes after it ended).
-- 'limit': p_max uses are taken already.
CREATE OR REPLACE FUNCTION public.call_ai_take(p_me uuid, p_call uuid, p_kind text, p_max integer)
RETURNS text LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  c calls%ROWTYPE;
  v_members integer;
  v_joined integer;
  v_me call_members%ROWTYPE;
  v_used integer;
BEGIN
  IF p_kind NOT IN ('piece', 'summary') OR p_max IS NULL OR p_max < 1 THEN
    RETURN 'forbidden';
  END IF;
  SELECT * INTO c FROM calls WHERE id = p_call;
  IF NOT FOUND OR c.answered_at IS NULL THEN RETURN 'forbidden'; END IF;
  SELECT * INTO v_me FROM call_members WHERE call_id = p_call AND profile_id = p_me;
  IF NOT FOUND OR v_me.joined_at IS NULL THEN RETURN 'forbidden'; END IF;
  -- A call of exactly two people, both of whom really joined.
  SELECT count(*), count(*) FILTER (WHERE joined_at IS NOT NULL)
    INTO v_members, v_joined FROM call_members WHERE call_id = p_call;
  IF v_members <> 2 OR v_joined <> 2 THEN RETURN 'forbidden'; END IF;

  IF p_kind = 'piece' THEN
    IF c.status <> 'active' OR v_me.state NOT IN ('calling', 'accepted') THEN
      RETURN 'window';
    END IF;
  ELSE
    IF c.status <> 'ended' OR c.ended_at IS NULL OR c.ended_at < now() - interval '10 minutes' THEN
      RETURN 'window';
    END IF;
  END IF;

  INSERT INTO call_ai_usage (call_id, profile_id) VALUES (p_call, p_me)
    ON CONFLICT (call_id, profile_id) DO NOTHING;
  SELECT CASE WHEN p_kind = 'piece' THEN pieces ELSE summaries END INTO v_used
    FROM call_ai_usage WHERE call_id = p_call AND profile_id = p_me FOR UPDATE;
  IF v_used >= p_max THEN RETURN 'limit'; END IF;
  UPDATE call_ai_usage
     SET pieces = pieces + CASE WHEN p_kind = 'piece' THEN 1 ELSE 0 END,
         summaries = summaries + CASE WHEN p_kind = 'summary' THEN 1 ELSE 0 END
   WHERE call_id = p_call AND profile_id = p_me;
  RETURN 'ok';
END $$;

REVOKE ALL ON FUNCTION public.call_ai_take(uuid, uuid, text, integer) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.call_ai_take(uuid, uuid, text, integer) TO service_role;
