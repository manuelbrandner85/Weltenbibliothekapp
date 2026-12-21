-- v225: Blocked people are kept per account (not per phone), and comments
-- can be reported like posts and chat messages.
-- Only the worker (service role) reads and writes these tables.
-- Idempotent: runs again on every push.

-- ── 1. Who blocked whom ───────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.user_blocks (
  blocker    uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  blocked    uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (blocker, blocked),
  CHECK (blocker <> blocked)
);
CREATE INDEX IF NOT EXISTS user_blocks_blocked ON public.user_blocks (blocked);
ALTER TABLE public.user_blocks ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.user_blocks FROM anon, authenticated;
GRANT ALL ON public.user_blocks TO service_role;

-- The profile of a person: content carries the sign-in id, calls and rooms
-- the profile id. A named own row comes first, then the bound one.
CREATE OR REPLACE FUNCTION public.person_profile(p_person uuid) RETURNS uuid
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT p.id FROM public.profiles p
  WHERE p.id = p_person OR p.auth_uid = p_person
  ORDER BY (p.id = p_person AND COALESCE(p.username, '') NOT LIKE 'user\_%' AND COALESCE(p.username, '') <> '') DESC,
    (p.auth_uid = p_person) IS TRUE DESC
  LIMIT 1
$$;
REVOKE ALL ON FUNCTION public.person_profile(uuid) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.person_profile(uuid) TO service_role;

-- True when p_owner has blocked p_other.
CREATE OR REPLACE FUNCTION public.has_blocked(p_owner uuid, p_other uuid) RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT EXISTS (SELECT 1 FROM public.user_blocks b
    WHERE b.blocker = public.person_profile(p_owner) AND b.blocked = public.person_profile(p_other))
$$;
REVOKE ALL ON FUNCTION public.has_blocked(uuid, uuid) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.has_blocked(uuid, uuid) TO service_role;

CREATE OR REPLACE FUNCTION public.user_block_list(p_me uuid) RETURNS jsonb
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT COALESCE(jsonb_agg(jsonb_build_object(
      'id', p.id, 'name', COALESCE(NULLIF(p.username, ''), 'Mitglied'),
      'uid', p.auth_uid, 'avatar', p.avatar_url)
      ORDER BY b.created_at DESC), '[]'::jsonb)
  FROM public.user_blocks b JOIN public.profiles p ON p.id = b.blocked
  WHERE b.blocker = p_me
$$;
REVOKE ALL ON FUNCTION public.user_block_list(uuid) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.user_block_list(uuid) TO service_role;

-- Blocks or unblocks by id or by exact name. Answers {blocks} or {error}.
CREATE OR REPLACE FUNCTION public.user_block_set(p_me uuid, p_id uuid, p_name text, p_on boolean) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE other uuid;
BEGIN
  IF p_id IS NOT NULL THEN
    other := public.person_profile(p_id);
  ELSE
    SELECT p.id INTO other FROM public.profiles p
      WHERE lower(p.username) = lower(btrim(COALESCE(p_name, ''))) AND btrim(COALESCE(p_name, '')) <> ''
      ORDER BY p.created_at LIMIT 1;
  END IF;
  IF other IS NULL THEN RETURN jsonb_build_object('error', 'Diese Person gibt es nicht mehr.'); END IF;
  IF other = p_me THEN RETURN jsonb_build_object('error', 'Dich selbst kannst du nicht blockieren.'); END IF;
  IF p_on THEN
    IF (SELECT count(*) FROM public.user_blocks WHERE blocker = p_me) >= 500 THEN
      RETURN jsonb_build_object('error', 'Mehr als 500 Personen kannst du nicht blockieren.');
    END IF;
    INSERT INTO public.user_blocks (blocker, blocked) VALUES (p_me, other) ON CONFLICT DO NOTHING;
  ELSE
    DELETE FROM public.user_blocks WHERE blocker = p_me AND blocked = other;
  END IF;
  RETURN jsonb_build_object('blocks', public.user_block_list(p_me));
END $$;
REVOKE ALL ON FUNCTION public.user_block_set(uuid, uuid, text, boolean) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.user_block_set(uuid, uuid, text, boolean) TO service_role;

-- The people of p_targets who have not blocked p_me.
CREATE OR REPLACE FUNCTION public.not_blocked_by(p_me uuid, p_targets uuid[]) RETURNS jsonb
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT COALESCE(jsonb_agg(t), '[]'::jsonb) FROM unnest(COALESCE(p_targets, '{}')) t
  WHERE NOT public.has_blocked(t, p_me)
$$;
REVOKE ALL ON FUNCTION public.not_blocked_by(uuid, uuid[]) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.not_blocked_by(uuid, uuid[]) TO service_role;

-- ── 2. Likes and comments of a blocked person bring no notice ─────────────
CREATE OR REPLACE FUNCTION public.skip_notice_of_blocked() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE sender text := NEW.data ->> 'from_user_id';
BEGIN
  IF NEW.user_id::text ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
     AND sender ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
     AND public.has_blocked(NEW.user_id::text::uuid, sender::uuid) THEN
    RETURN NULL;
  END IF;
  RETURN NEW;
END $$;
DROP TRIGGER IF EXISTS aa_skip_blocked ON public.notification_queue;
CREATE TRIGGER aa_skip_blocked BEFORE INSERT ON public.notification_queue
  FOR EACH ROW EXECUTE FUNCTION public.skip_notice_of_blocked();

-- ── 2b. Calls and invitations of a blocked person stay out of sight ───────
-- The other side sees an open invitation or an unanswered call, as with
-- anybody who does not react. Nothing tells that person about the block.
CREATE OR REPLACE FUNCTION public.private_room_invitations(p_me uuid) RETURNS jsonb
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT COALESCE(jsonb_agg(jsonb_build_object(
           'room_id', r.id, 'name', r.name, 'world', r.world, 'invited_at', m.joined_at,
           'invited_by', COALESCE(NULLIF(p.username, ''), 'Mitglied'), 'invited_by_avatar', p.avatar_url,
           'members', (SELECT count(*) FROM private_room_members x
                        WHERE x.room_id = r.id AND x.status = 'accepted'))
           ORDER BY m.joined_at DESC), '[]'::jsonb)
    FROM private_room_members m
    JOIN private_rooms r ON r.id = m.room_id
    LEFT JOIN profiles p ON p.id = m.added_by
   WHERE m.profile_id = p_me AND m.status = 'invited'
     AND NOT public.has_blocked(p_me, m.added_by)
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
       AND NOT (me.invited_by IS NOT NULL AND me.state IN ('ringing', 'missed')
                AND public.has_blocked(p_me, me.invited_by))
     ORDER BY c.created_at DESC
     LIMIT LEAST(GREATEST(COALESCE(p_limit, 60), 1), 200)
  ) h
$$;

-- ── 3. Reported comments ──────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.reported_comments (
  id               uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  comment_id       uuid NOT NULL,
  post_id          uuid,
  world            text,
  reporter_id      text NOT NULL,
  reporter_name    text,
  target_user      text,
  author_id        text,
  content_snapshot text,
  reason           text NOT NULL DEFAULT 'other',
  notes            text,
  status           text NOT NULL DEFAULT 'open'
                     CHECK (status IN ('open', 'reviewed', 'dismissed', 'actioned')),
  reviewed_by      text,
  reviewed_at      timestamptz,
  resolution_note  text,
  created_at       timestamptz NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX IF NOT EXISTS reported_comments_once
  ON public.reported_comments (comment_id, reporter_id) WHERE status = 'open';
CREATE INDEX IF NOT EXISTS reported_comments_status_time
  ON public.reported_comments (status, created_at DESC);
ALTER TABLE public.reported_comments ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.reported_comments FROM anon, authenticated;
GRANT ALL ON public.reported_comments TO service_role;
