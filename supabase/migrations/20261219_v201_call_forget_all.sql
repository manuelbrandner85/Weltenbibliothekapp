-- v201: empty my own call log in one step. Like call_forget, only finished
-- calls leave my list; the other people keep theirs. A call nobody lists any
-- more is removed for good.
CREATE OR REPLACE FUNCTION public.call_forget_all(p_me uuid)
RETURNS integer LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_ids uuid[];
  v_gone integer;
BEGIN
  WITH gone AS (
    DELETE FROM call_members m USING calls c
     WHERE m.profile_id = p_me AND c.id = m.call_id AND c.status = 'ended'
    RETURNING m.call_id)
  SELECT array_agg(call_id), count(*) INTO v_ids, v_gone FROM gone;
  DELETE FROM calls c WHERE c.id = ANY(COALESCE(v_ids, '{}'))
     AND NOT EXISTS (SELECT 1 FROM call_members m WHERE m.call_id = c.id);
  RETURN COALESCE(v_gone, 0);
END $$;

REVOKE ALL ON FUNCTION public.call_forget_all(uuid) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.call_forget_all(uuid) TO service_role;
