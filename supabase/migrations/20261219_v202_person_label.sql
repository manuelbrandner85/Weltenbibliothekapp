-- v202: calls show the name a person chose. Before, only the account name
-- was used, so people without one appeared as "user_" with a long number.
-- person_label: chosen display name, else a real account name, else
-- "Mitglied"; automatic names ("user_" + number/code) are never shown.
CREATE OR REPLACE FUNCTION public.person_label(p_username text, p_display text)
RETURNS text LANGUAGE sql IMMUTABLE SET search_path = public AS $$
  SELECT COALESCE(
    (SELECT v FROM unnest(ARRAY[btrim(p_display), btrim(p_username)]) WITH ORDINALITY AS t(v, n)
      WHERE v IS NOT NULL AND v <> '' AND v !~* '^user_[0-9a-f_]{8,}$'
      ORDER BY n LIMIT 1),
    'Mitglied')
$$;

GRANT EXECUTE ON FUNCTION public.person_label(text, text) TO anon, authenticated, service_role;

CREATE OR REPLACE FUNCTION public.call_person(p_id uuid) RETURNS jsonb
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT jsonb_build_object('id', p.id, 'name', public.person_label(p.username, p.display_name),
                            'avatar', p.avatar_url)
    FROM profiles p
   WHERE p.id = p_id AND NOT COALESCE(p.is_banned, false)
$$;

CREATE OR REPLACE FUNCTION public.call_view(p_me uuid, p_call uuid) RETURNS jsonb
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT jsonb_build_object(
      'id', c.id, 'room_name', c.room_name, 'video', c.video, 'status', c.status,
      'created_by', c.created_by, 'created_at', c.created_at, 'answered_at', c.answered_at,
      'ended_at', c.ended_at,
      'members', COALESCE((
        SELECT jsonb_agg(jsonb_build_object(
                 'id', m.profile_id, 'state', m.state,
                 'name', public.person_label(p.username, p.display_name), 'avatar', p.avatar_url)
               ORDER BY m.invited_at)
          FROM call_members m JOIN profiles p ON p.id = m.profile_id
         WHERE m.call_id = c.id), '[]'::jsonb))
    FROM calls c
   WHERE c.id = p_call
     AND EXISTS (SELECT 1 FROM call_members m WHERE m.call_id = c.id AND m.profile_id = p_me)
$$;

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
                   'name', public.person_label(p.username, p.display_name), 'avatar', p.avatar_url,
                   'state', o.state) ORDER BY o.invited_at)
            FROM call_members o JOIN profiles p ON p.id = o.profile_id
           WHERE o.call_id = c.id AND o.profile_id <> p_me), '[]'::jsonb)) AS x
      FROM call_members me JOIN calls c ON c.id = me.call_id
     WHERE me.profile_id = p_me AND me.hidden_at IS NULL
     ORDER BY c.created_at DESC
     LIMIT LEAST(GREATEST(COALESCE(p_limit, 60), 1), 200)
  ) h
$$;

DO $$
DECLARE f text;
BEGIN
  FOREACH f IN ARRAY ARRAY['call_person(uuid)', 'call_view(uuid, uuid)', 'call_history(uuid, integer)'] LOOP
    EXECUTE format('REVOKE ALL ON FUNCTION public.%s FROM PUBLIC, anon, authenticated', f);
    EXECUTE format('GRANT EXECUTE ON FUNCTION public.%s TO service_role', f);
  END LOOP;
END $$;
