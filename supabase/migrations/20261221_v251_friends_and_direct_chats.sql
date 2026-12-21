-- v251: friends and direct messages.
-- Friends: a request that the other person accepts. Direct chats between two
-- people and small groups of friends: messages stay until somebody deletes
-- them, or for 24 hours when the chat is set to that.
-- Only the people of a chat read it, nobody else and no role. What somebody
-- reports is copied into the report, only that one message.
-- Writing goes through the worker, which checks the person and calls the
-- functions below with the service role. Idempotent.

-- ── 1. Tables ─────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.friendships (
  a uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  b uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  asked_by uuid NOT NULL,
  status text NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'accepted', 'declined')),
  created_at timestamptz NOT NULL DEFAULT now(),
  answered_at timestamptz,
  PRIMARY KEY (a, b),
  CHECK (a < b),
  CHECK (asked_by IN (a, b))
);
CREATE INDEX IF NOT EXISTS friendships_b_idx ON public.friendships (b);

CREATE TABLE IF NOT EXISTS public.reach_settings (
  profile_id uuid PRIMARY KEY REFERENCES public.profiles(id) ON DELETE CASCADE,
  messages_from text NOT NULL DEFAULT 'all' CHECK (messages_from IN ('all', 'friends', 'none')),
  calls_from text NOT NULL DEFAULT 'all' CHECK (calls_from IN ('all', 'friends', 'none')),
  show_online boolean NOT NULL DEFAULT true,
  read_ticks boolean NOT NULL DEFAULT true,
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.dm_chats (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  kind text NOT NULL DEFAULT 'direct' CHECK (kind IN ('direct', 'group')),
  -- both ids of a direct chat, so two people never get two chats
  pair text UNIQUE,
  name text CHECK (name IS NULL OR char_length(name) BETWEEN 1 AND 60),
  vanish boolean NOT NULL DEFAULT false,
  created_by uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  CHECK ((kind = 'direct') = (pair IS NOT NULL))
);

CREATE TABLE IF NOT EXISTS public.dm_members (
  chat_id uuid NOT NULL REFERENCES public.dm_chats(id) ON DELETE CASCADE,
  profile_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  role text NOT NULL DEFAULT 'member' CHECK (role IN ('owner', 'member')),
  joined_at timestamptz NOT NULL DEFAULT clock_timestamp(),
  last_read_at timestamptz NOT NULL DEFAULT now(),
  -- the person emptied this chat for themself: nothing older is shown
  cleared_at timestamptz,
  muted boolean NOT NULL DEFAULT false,
  PRIMARY KEY (chat_id, profile_id)
);
CREATE INDEX IF NOT EXISTS dm_members_profile_idx ON public.dm_members (profile_id);

CREATE TABLE IF NOT EXISTS public.dm_messages (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  chat_id uuid NOT NULL REFERENCES public.dm_chats(id) ON DELETE CASCADE,
  profile_id uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  kind text NOT NULL DEFAULT 'text' CHECK (kind IN ('text', 'image', 'gif', 'voice', 'info')),
  content text NOT NULL DEFAULT '' CHECK (char_length(content) <= 4000),
  media_url text CHECK (media_url IS NULL OR (media_url ~ '^https://' AND char_length(media_url) <= 600)),
  seconds integer CHECK (seconds IS NULL OR seconds BETWEEN 0 AND 600),
  -- loudness of a voice message, one hex digit per bar
  wave text CHECK (wave IS NULL OR wave ~ '^[0-9a-f]{1,64}$'),
  transcript text CHECK (transcript IS NULL OR char_length(transcript) <= 8000),
  reply_to_id uuid REFERENCES public.dm_messages(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
  edited_at timestamptz,
  deleted_at timestamptz,
  expires_at timestamptz,
  -- the receiver has blocked the sender: only the sender sees it
  held boolean NOT NULL DEFAULT false
);
CREATE INDEX IF NOT EXISTS dm_messages_chat_idx ON public.dm_messages (chat_id, created_at DESC);
CREATE INDEX IF NOT EXISTS dm_messages_expires_idx ON public.dm_messages (expires_at) WHERE expires_at IS NOT NULL;

CREATE TABLE IF NOT EXISTS public.dm_reactions (
  message_id uuid NOT NULL REFERENCES public.dm_messages(id) ON DELETE CASCADE,
  profile_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  chat_id uuid NOT NULL REFERENCES public.dm_chats(id) ON DELETE CASCADE,
  emoji text NOT NULL CHECK (char_length(emoji) BETWEEN 1 AND 16),
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (message_id, profile_id)
);

-- What the others may know: until when somebody has got and read messages.
-- read_at stays empty while the person has read ticks switched off.
CREATE TABLE IF NOT EXISTS public.dm_receipts (
  chat_id uuid NOT NULL REFERENCES public.dm_chats(id) ON DELETE CASCADE,
  profile_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  got_at timestamptz,
  read_at timestamptz,
  PRIMARY KEY (chat_id, profile_id)
);

-- What somebody changes after the other person has blocked them stays with
-- them: their own view shows it, the other one keeps what was there. So a
-- block is felt by nobody.
ALTER TABLE public.dm_messages ADD COLUMN IF NOT EXISTS own_content text
  CHECK (own_content IS NULL OR char_length(own_content) <= 4000);
ALTER TABLE public.dm_messages ADD COLUMN IF NOT EXISTS own_edited_at timestamptz;
ALTER TABLE public.dm_members ADD COLUMN IF NOT EXISTS own_vanish boolean;

-- Voice messages turned into text per person and day.
CREATE TABLE IF NOT EXISTS public.dm_transcript_use (
  profile_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  day date NOT NULL,
  n integer NOT NULL DEFAULT 0,
  PRIMARY KEY (profile_id, day)
);

DO $$
DECLARE t text;
BEGIN
  FOREACH t IN ARRAY ARRAY['friendships', 'reach_settings', 'dm_chats', 'dm_members', 'dm_messages',
                           'dm_reactions', 'dm_receipts', 'dm_transcript_use'] LOOP
    EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY', t);
    EXECUTE format('REVOKE ALL ON public.%I FROM anon, authenticated', t);
    EXECUTE format('GRANT ALL ON public.%I TO service_role', t);
  END LOOP;
END $$;

-- ── 2. Live updates: the people of a chat may read, nobody writes ─────────
CREATE OR REPLACE FUNCTION public.dm_is_member(p_chat uuid) RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT EXISTS (SELECT 1 FROM dm_members m
                  WHERE m.chat_id = p_chat AND m.profile_id = public.person_profile(auth.uid()))
$$;
CREATE OR REPLACE FUNCTION public.dm_may_see(p_chat uuid, p_from uuid, p_at timestamptz, p_held boolean, p_until timestamptz)
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT EXISTS (SELECT 1 FROM dm_members m
                  WHERE m.chat_id = p_chat AND m.profile_id = public.person_profile(auth.uid())
                    AND (p_from = m.profile_id OR (NOT p_held AND p_at >= m.joined_at))
                    AND (m.cleared_at IS NULL OR p_at > m.cleared_at)
                    AND (p_until IS NULL OR p_until > now()))
$$;
REVOKE ALL ON FUNCTION public.dm_is_member(uuid) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.dm_may_see(uuid, uuid, timestamptz, boolean, timestamptz) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.dm_is_member(uuid) TO authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.dm_may_see(uuid, uuid, timestamptz, boolean, timestamptz) TO authenticated, service_role;

-- The app only takes the event as a sign to load again through the worker.
-- So nothing but the ids can be read here: no text, no held mark, no read tick.
GRANT SELECT (id, chat_id, created_at) ON public.dm_messages TO authenticated;
GRANT SELECT (message_id, profile_id, chat_id) ON public.dm_reactions TO authenticated;
GRANT SELECT (chat_id, profile_id) ON public.dm_receipts TO authenticated;
DROP POLICY IF EXISTS dm_messages_read ON public.dm_messages;
CREATE POLICY dm_messages_read ON public.dm_messages FOR SELECT TO authenticated
  USING (public.dm_may_see(chat_id, profile_id, created_at, held, expires_at));
DROP POLICY IF EXISTS dm_reactions_read ON public.dm_reactions;
CREATE POLICY dm_reactions_read ON public.dm_reactions FOR SELECT TO authenticated
  USING (public.dm_is_member(chat_id));
DROP POLICY IF EXISTS dm_receipts_read ON public.dm_receipts;
CREATE POLICY dm_receipts_read ON public.dm_receipts FOR SELECT TO authenticated
  USING (public.dm_is_member(chat_id));

DO $$
DECLARE t text;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_publication WHERE pubname = 'supabase_realtime') THEN RETURN; END IF;
  FOREACH t IN ARRAY ARRAY['dm_messages', 'dm_reactions', 'dm_receipts'] LOOP
    IF NOT EXISTS (SELECT 1 FROM pg_publication_tables
                    WHERE pubname = 'supabase_realtime' AND schemaname = 'public' AND tablename = t) THEN
      EXECUTE format('ALTER PUBLICATION supabase_realtime ADD TABLE public.%I', t);
    END IF;
  END LOOP;
END $$;

-- ── 3. Online display ─────────────────────────────────────────────────────
-- Whoever hides it is stored with the day before only, so no list and no
-- other place in the app can show more.
CREATE OR REPLACE FUNCTION public.hide_last_seen() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
BEGIN
  IF NEW.last_seen_at IS DISTINCT FROM OLD.last_seen_at
     AND EXISTS (SELECT 1 FROM public.reach_settings s
                  WHERE NOT s.show_online AND s.profile_id IN (NEW.id, public.person_profile(NEW.id))) THEN
    NEW.last_seen_at := date_trunc('day', now()) - interval '1 hour';
  END IF;
  RETURN NEW;
END $$;
REVOKE ALL ON FUNCTION public.hide_last_seen() FROM PUBLIC, anon, authenticated;
DROP TRIGGER IF EXISTS zz_hide_last_seen ON public.profiles;
CREATE TRIGGER zz_hide_last_seen BEFORE UPDATE OF last_seen_at ON public.profiles
  FOR EACH ROW EXECUTE FUNCTION public.hide_last_seen();

-- The newest sign of life of a person, null when hidden. A person can have
-- two rows (own sign-in and bound profile), the newer one counts.
CREATE OR REPLACE FUNCTION public.person_seen(p_id uuid) RETURNS timestamptz
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT CASE WHEN COALESCE((SELECT s.show_online FROM reach_settings s WHERE s.profile_id = p_id), true)
    THEN (SELECT max(x.last_seen_at) FROM profiles p
            JOIN profiles x ON x.id = p.id OR x.id = p.auth_uid WHERE p.id = p_id) END
$$;

-- May p_me see whether p_other is here: not when it is hidden, not after a block.
CREATE OR REPLACE FUNCTION public.person_shown(p_me uuid, p_other uuid) RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT COALESCE((SELECT s.show_online FROM reach_settings s WHERE s.profile_id = p_other), true)
     AND NOT public.has_blocked(p_other, p_me)
$$;

-- ── 4. Friends ────────────────────────────────────────────────────────────
CREATE OR REPLACE FUNCTION public.are_friends(p_a uuid, p_b uuid) RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT EXISTS (SELECT 1 FROM friendships f
                  WHERE f.a = LEAST(p_a, p_b) AND f.b = GREATEST(p_a, p_b) AND f.status = 'accepted')
$$;

-- none | friend | asked (I asked) | asks (the other one asked me)
CREATE OR REPLACE FUNCTION public.friend_state(p_me uuid, p_other uuid) RETURNS text
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT COALESCE((SELECT CASE
      WHEN f.status = 'accepted' THEN 'friend'
      -- a declined request looks open to the one who asked
      WHEN f.asked_by = p_me THEN 'asked'
      WHEN f.status = 'pending' THEN 'asks' END
    FROM friendships f WHERE f.a = LEAST(p_me, p_other) AND f.b = GREATEST(p_me, p_other)), 'none')
$$;

CREATE OR REPLACE FUNCTION public.friend_person(p_me uuid, p_other uuid) RETURNS jsonb
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT jsonb_build_object(
    'id', p.id, 'uid', p.auth_uid, 'name', public.person_label(p.username, p.display_name),
    'username', p.username, 'avatar', p.avatar_url,
    'state', public.friend_state(p_me, p.id),
    'seen_at', s.seen, 'online', COALESCE(s.seen > now() - interval '3 minutes', false),
    'blocked', public.has_blocked(p_me, p.id))
  FROM profiles p, LATERAL (SELECT CASE WHEN public.person_shown(p_me, p.id) THEN public.person_seen(p.id) END AS seen) s
  WHERE p.id = p_other AND NOT COALESCE(p.is_banned, false)
$$;

CREATE OR REPLACE FUNCTION public.reach_settings_of(p_me uuid) RETURNS jsonb
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT jsonb_build_object(
    'messages_from', COALESCE(max(s.messages_from), 'all'), 'calls_from', COALESCE(max(s.calls_from), 'all'),
    'show_online', COALESCE(bool_and(s.show_online), true), 'read_ticks', COALESCE(bool_and(s.read_ticks), true))
  FROM reach_settings s WHERE s.profile_id = p_me
$$;

CREATE OR REPLACE FUNCTION public.friend_list(p_me uuid) RETURNS jsonb
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  WITH x AS (
    SELECT public.friend_person(p_me, CASE WHEN f.a = p_me THEN f.b ELSE f.a END) AS v, f.created_at
      FROM friendships f WHERE p_me IN (f.a, f.b))
  SELECT jsonb_build_object(
    'friends', COALESCE(jsonb_agg(v ORDER BY (v->>'online')::boolean DESC, lower(v->>'name'))
      FILTER (WHERE v->>'state' = 'friend'), '[]'::jsonb),
    'incoming', COALESCE(jsonb_agg(v ORDER BY created_at DESC)
      FILTER (WHERE v->>'state' = 'asks' AND NOT (v->>'blocked')::boolean), '[]'::jsonb),
    'outgoing', COALESCE(jsonb_agg(v ORDER BY created_at DESC)
      FILTER (WHERE v->>'state' = 'asked'), '[]'::jsonb),
    'settings', public.reach_settings_of(p_me))
  FROM x WHERE v IS NOT NULL
$$;

CREATE OR REPLACE FUNCTION public.friend_find(p_me uuid, p_q text) RETURNS jsonb
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  WITH q AS (SELECT lower(btrim(COALESCE(p_q, ''))) AS t),
  hit AS (
    SELECT p.id, public.person_label(p.username, p.display_name) AS name, lower(COALESCE(p.username, '')) AS un, q.t
      FROM profiles p, q
     WHERE char_length(q.t) >= 2 AND p.id <> p_me AND NOT COALESCE(p.is_banned, false)
       AND COALESCE(p.auth_uid <> p_me, true)
       AND public.person_label(p.username, p.display_name) <> 'Mitglied'
       AND (position(q.t IN lower(COALESCE(p.username, ''))) > 0
         OR position(q.t IN lower(COALESCE(p.display_name, ''))) > 0)
     ORDER BY (lower(COALESCE(p.username, '')) = q.t) DESC,
              position(q.t IN lower(public.person_label(p.username, p.display_name))) = 1 DESC, 2
     LIMIT 25)
  SELECT COALESCE(jsonb_agg(public.friend_person(p_me, h.id)
      ORDER BY (h.un = h.t) DESC, (position(h.t IN lower(h.name)) = 1) DESC, h.name), '[]'::jsonb) FROM hit h
$$;

-- Asks somebody. When that person asked before, both are friends now.
-- 'tell' names whom to notify and what happened.
CREATE OR REPLACE FUNCTION public.friend_ask(p_me uuid, p_other uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  other uuid := public.person_profile(p_other);
  f friendships;
BEGIN
  IF other IS NULL OR call_person(other) IS NULL THEN
    RETURN jsonb_build_object('error', 'Diese Person gibt es nicht mehr.');
  END IF;
  IF other = p_me THEN RETURN jsonb_build_object('error', 'Das bist du selbst.'); END IF;
  IF call_person(p_me) IS NULL OR public.member_blocked(p_me, false) THEN
    RETURN jsonb_build_object('error', 'Dein Profil kann gerade keine Anfragen schicken.');
  END IF;
  IF public.has_blocked(p_me, other) THEN
    RETURN jsonb_build_object('error', 'Du hast diese Person blockiert. Hebe zuerst die Blockierung auf.');
  END IF;
  SELECT * INTO f FROM friendships WHERE a = LEAST(p_me, other) AND b = GREATEST(p_me, other) FOR UPDATE;
  IF f.status = 'accepted' THEN
    RETURN jsonb_build_object('person', friend_person(p_me, other));
  END IF;
  IF f.asked_by = other AND public.has_blocked(other, p_me) THEN
    -- An old request of somebody who has blocked me since never makes us
    -- friends. It looks like any other open request, a block stays private.
    UPDATE friendships SET status = 'pending', asked_by = p_me, created_at = now(), answered_at = NULL
     WHERE a = f.a AND b = f.b;
    RETURN jsonb_build_object('person', friend_person(p_me, other));
  END IF;
  IF f.asked_by = other THEN
    UPDATE friendships SET status = 'accepted', answered_at = now() WHERE a = f.a AND b = f.b;
    RETURN jsonb_build_object('person', friend_person(p_me, other), 'tell', 'friend_yes', 'to', other);
  END IF;
  -- asked before: a declined request may be repeated after a week
  IF f.asked_by = p_me THEN
    IF f.status = 'declined' AND f.answered_at < now() - interval '7 days' THEN
      UPDATE friendships SET status = 'pending', created_at = now(), answered_at = NULL WHERE a = f.a AND b = f.b;
      RETURN jsonb_build_object('person', friend_person(p_me, other), 'tell', 'friend_ask', 'to', other);
    END IF;
    RETURN jsonb_build_object('person', friend_person(p_me, other));
  END IF;
  IF (SELECT count(*) FROM friendships WHERE asked_by = p_me AND status = 'pending') >= 50 THEN
    RETURN jsonb_build_object('error', 'Du hast schon 50 offene Anfragen. Warte erst auf Antworten.');
  END IF;
  INSERT INTO friendships (a, b, asked_by) VALUES (LEAST(p_me, other), GREATEST(p_me, other), p_me)
    ON CONFLICT DO NOTHING;
  RETURN jsonb_build_object('person', friend_person(p_me, other), 'tell', 'friend_ask', 'to', other);
END $$;

CREATE OR REPLACE FUNCTION public.friend_answer(p_me uuid, p_other uuid, p_yes boolean) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE other uuid := public.person_profile(p_other);
BEGIN
  IF p_yes AND (public.has_blocked(p_me, other) OR public.has_blocked(other, p_me)) THEN
    RETURN jsonb_build_object('error', 'Diese Anfrage gibt es nicht mehr.');
  END IF;
  UPDATE friendships SET status = CASE WHEN p_yes THEN 'accepted' ELSE 'declined' END, answered_at = now()
   WHERE a = LEAST(p_me, other) AND b = GREATEST(p_me, other) AND asked_by = other AND status = 'pending';
  IF NOT FOUND THEN RETURN jsonb_build_object('error', 'Diese Anfrage gibt es nicht mehr.'); END IF;
  RETURN jsonb_build_object('person', friend_person(p_me, other), 'to', other)
    || CASE WHEN p_yes THEN jsonb_build_object('tell', 'friend_yes') ELSE '{}'::jsonb END;
END $$;

-- Ends a friendship or takes back my own request. A request I declined stays
-- declined, so removing never opens it again.
CREATE OR REPLACE FUNCTION public.friend_remove(p_me uuid, p_other uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE other uuid := public.person_profile(p_other);
BEGIN
  DELETE FROM friendships WHERE a = LEAST(p_me, other) AND b = GREATEST(p_me, other)
     AND (status = 'accepted' OR (status = 'pending' AND asked_by = p_me));
  RETURN jsonb_build_object('person', friend_person(p_me, other));
END $$;

-- Whoever blocks somebody is no longer friends with that person, and open
-- requests between the two are gone.
CREATE OR REPLACE FUNCTION public.unfriend_blocked() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
BEGIN
  DELETE FROM public.friendships
   WHERE a = LEAST(NEW.blocker, NEW.blocked) AND b = GREATEST(NEW.blocker, NEW.blocked)
     AND status IN ('accepted', 'pending');
  RETURN NEW;
END $$;
REVOKE ALL ON FUNCTION public.unfriend_blocked() FROM PUBLIC, anon, authenticated;
DROP TRIGGER IF EXISTS unfriend_blocked ON public.user_blocks;
CREATE TRIGGER unfriend_blocked AFTER INSERT ON public.user_blocks
  FOR EACH ROW EXECUTE FUNCTION public.unfriend_blocked();

-- ── 5. Who may reach me ───────────────────────────────────────────────────
-- Only the keys that are sent change.
CREATE OR REPLACE FUNCTION public.reach_settings_set(p_me uuid, p_set jsonb) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE s reach_settings;
BEGIN
  INSERT INTO reach_settings (profile_id) VALUES (p_me) ON CONFLICT DO NOTHING;
  UPDATE reach_settings r SET
    messages_from = CASE WHEN p_set->>'messages_from' IN ('all', 'friends', 'none') THEN p_set->>'messages_from' ELSE r.messages_from END,
    calls_from = CASE WHEN p_set->>'calls_from' IN ('all', 'friends', 'none') THEN p_set->>'calls_from' ELSE r.calls_from END,
    show_online = CASE WHEN jsonb_typeof(p_set->'show_online') = 'boolean' THEN (p_set->>'show_online')::boolean ELSE r.show_online END,
    read_ticks = CASE WHEN jsonb_typeof(p_set->'read_ticks') = 'boolean' THEN (p_set->>'read_ticks')::boolean ELSE r.read_ticks END,
    updated_at = now()
   WHERE r.profile_id = p_me RETURNING * INTO s;
  IF NOT s.read_ticks THEN UPDATE dm_receipts SET read_at = NULL WHERE profile_id = p_me AND read_at IS NOT NULL; END IF;
  -- hidden from now on, and at once
  IF p_set ? 'show_online' THEN
    UPDATE profiles p SET last_seen_at = clock_timestamp()
     WHERE p.id = p_me OR p.id = (SELECT x.auth_uid FROM profiles x WHERE x.id = p_me);
  END IF;
  RETURN reach_settings_of(p_me);
END $$;

-- The people of p_targets who take calls or messages of p_me.
CREATE OR REPLACE FUNCTION public.reach_allowed(p_me uuid, p_targets uuid[], p_kind text) RETURNS jsonb
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT COALESCE(jsonb_agg(t), '[]'::jsonb) FROM unnest(COALESCE(p_targets, '{}')) t
    LEFT JOIN reach_settings s ON s.profile_id = t
   WHERE CASE COALESCE(CASE WHEN p_kind = 'call' THEN s.calls_from ELSE s.messages_from END, 'all')
           WHEN 'all' THEN true WHEN 'friends' THEN are_friends(p_me, t) ELSE false END
$$;

-- Null when p_me may write to p_other, else the reason for the app.
CREATE OR REPLACE FUNCTION public.dm_refusal(p_me uuid, p_other uuid) RETURNS text
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = public AS $$
BEGIN
  IF call_person(p_me) IS NULL OR public.member_blocked(p_me, false) THEN
    RETURN 'Dein Profil kann gerade nicht schreiben.';
  END IF;
  IF p_other IS NULL OR call_person(p_other) IS NULL THEN RETURN 'Diese Person gibt es nicht mehr.'; END IF;
  IF public.has_blocked(p_me, p_other) THEN
    RETURN 'Du hast diese Person blockiert. Hebe zuerst die Blockierung auf.';
  END IF;
  IF jsonb_array_length(reach_allowed(p_me, ARRAY[p_other], 'message')) = 0 THEN
    RETURN CASE (SELECT s.messages_from FROM reach_settings s WHERE s.profile_id = p_other)
      WHEN 'friends' THEN 'Diese Person nimmt nur Nachrichten von Freunden an. Schick ihr zuerst eine Freundschaftsanfrage.'
      ELSE 'Diese Person nimmt gerade keine Direktnachrichten an.' END;
  END IF;
  RETURN NULL;
END $$;

-- ── 6. Chats ──────────────────────────────────────────────────────────────
CREATE OR REPLACE FUNCTION public.dm_other(p_me uuid, p_chat uuid) RETURNS uuid
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT m.profile_id FROM dm_members m JOIN dm_chats c ON c.id = m.chat_id
   WHERE c.id = p_chat AND c.kind = 'direct' AND m.profile_id <> p_me LIMIT 1
$$;

-- Messages of a chat as one member sees them. In a group nothing of people
-- this member has blocked.
CREATE OR REPLACE FUNCTION public.dm_visible(p_me uuid, p_chat uuid) RETURNS SETOF dm_messages
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT x.* FROM dm_messages x JOIN dm_members m ON m.chat_id = x.chat_id AND m.profile_id = p_me
   WHERE x.chat_id = p_chat
     AND (x.profile_id = p_me OR (NOT x.held AND x.created_at >= m.joined_at))
     AND (m.cleared_at IS NULL OR x.created_at > m.cleared_at)
     AND (x.expires_at IS NULL OR x.expires_at > now())
     AND (x.kind = 'info' OR NOT EXISTS (
       SELECT 1 FROM user_blocks b JOIN dm_chats c ON c.id = p_chat AND c.kind = 'group'
        WHERE b.blocker = p_me AND b.blocked = x.profile_id))
$$;

CREATE OR REPLACE FUNCTION public.dm_view(p_me uuid, p_chat uuid) RETURNS jsonb
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT jsonb_build_object(
    'id', c.id, 'kind', c.kind, 'name', c.name, 'vanish', COALESCE(me.own_vanish, c.vanish), 'created_at', c.created_at,
    'my_role', me.role, 'muted', me.muted,
    'other', friend_person(p_me, dm_other(p_me, c.id)),
    'refusal', CASE WHEN c.kind = 'direct' THEN dm_refusal(p_me, dm_other(p_me, c.id)) END,
    'members', (SELECT jsonb_agg(friend_person(p_me, m.profile_id) || jsonb_build_object('role', m.role)
                                 ORDER BY m.role DESC, m.joined_at)
                  FROM dm_members m WHERE m.chat_id = c.id AND friend_person(p_me, m.profile_id) IS NOT NULL),
    -- read ticks go both ways: whoever hides theirs sees none
    'receipts', COALESCE((SELECT jsonb_agg(jsonb_build_object('id', r.profile_id, 'got_at', r.got_at, 'read_at',
                    CASE WHEN (reach_settings_of(p_me)->>'read_ticks')::boolean THEN r.read_at END))
                  FROM dm_receipts r JOIN dm_members m ON m.chat_id = r.chat_id AND m.profile_id = r.profile_id
                 WHERE r.chat_id = c.id AND r.profile_id <> p_me), '[]'::jsonb),
    'last', (SELECT jsonb_build_object('text', left(CASE WHEN x.profile_id = p_me THEN COALESCE(x.own_content, x.content) ELSE x.content END, 160), 'type', x.kind, 'at', x.created_at,
                    'mine', x.profile_id IS NOT DISTINCT FROM p_me, 'deleted', x.deleted_at IS NOT NULL,
                    'seconds', x.seconds,
                    'name', (SELECT person_label(p.username, p.display_name) FROM profiles p WHERE p.id = x.profile_id))
               FROM dm_visible(p_me, c.id) x ORDER BY x.created_at DESC LIMIT 1),
    'unread', (SELECT count(*) FROM dm_visible(p_me, c.id) x
                WHERE x.profile_id IS DISTINCT FROM p_me AND x.kind <> 'info' AND x.deleted_at IS NULL
                  AND x.created_at > me.last_read_at))
  FROM dm_chats c JOIN dm_members me ON me.chat_id = c.id AND me.profile_id = p_me
  WHERE c.id = p_chat
$$;

-- Everything new counts as delivered once the app of the person has loaded it.
CREATE OR REPLACE FUNCTION public.dm_got(p_me uuid, p_chat uuid) RETURNS void
LANGUAGE sql SECURITY DEFINER SET search_path = public AS $$
  INSERT INTO dm_receipts AS r (chat_id, profile_id, got_at)
    SELECT m.chat_id, p_me, max(x.created_at)
      FROM dm_members m JOIN dm_messages x ON x.chat_id = m.chat_id AND x.profile_id <> p_me AND NOT x.held
     WHERE m.profile_id = p_me AND (p_chat IS NULL OR m.chat_id = p_chat)
     GROUP BY m.chat_id
  ON CONFLICT (chat_id, profile_id) DO UPDATE SET got_at = EXCLUDED.got_at
    WHERE r.got_at IS NULL OR r.got_at < EXCLUDED.got_at
$$;

CREATE OR REPLACE FUNCTION public.dm_list(p_me uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  PERFORM dm_got(p_me, NULL);
  RETURN jsonb_build_object(
    'requests', jsonb_array_length(friend_list(p_me)->'incoming'),
    'chats', COALESCE((
      SELECT jsonb_agg(v ORDER BY COALESCE(v #>> '{last,at}', v->>'created_at')::timestamptz DESC)
        FROM (SELECT dm_view(p_me, m.chat_id) AS v FROM dm_members m WHERE m.profile_id = p_me) s
       WHERE jsonb_typeof(v->'last') = 'object' OR v->>'kind' = 'group'), '[]'::jsonb));
END $$;

-- Unread messages in chats that are not muted, plus open friend requests.
CREATE OR REPLACE FUNCTION public.dm_badge(p_me uuid) RETURNS jsonb
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT jsonb_build_object(
    'unread', (SELECT count(*) FROM dm_members m, LATERAL dm_visible(p_me, m.chat_id) x
                WHERE m.profile_id = p_me AND NOT m.muted AND x.profile_id IS DISTINCT FROM p_me
                  AND x.kind <> 'info' AND x.deleted_at IS NULL AND x.created_at > m.last_read_at),
    'requests', jsonb_array_length(friend_list(p_me)->'incoming'))
$$;

CREATE OR REPLACE FUNCTION public.dm_open(p_me uuid, p_other uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  other uuid := public.person_profile(p_other);
  v_pair text;
  v_chat uuid;
  no text;
BEGIN
  IF other = p_me THEN RETURN jsonb_build_object('error', 'Das bist du selbst.'); END IF;
  v_pair := LEAST(p_me, other)::text || ':' || GREATEST(p_me, other)::text;
  SELECT c.id INTO v_chat FROM dm_chats c WHERE c.pair = v_pair;
  IF v_chat IS NULL THEN
    no := dm_refusal(p_me, other);
    IF no IS NOT NULL THEN RETURN jsonb_build_object('error', no); END IF;
    INSERT INTO dm_chats (kind, pair, created_by) VALUES ('direct', v_pair, p_me)
      ON CONFLICT (pair) DO UPDATE SET pair = EXCLUDED.pair RETURNING id INTO v_chat;
    INSERT INTO dm_members (chat_id, profile_id) VALUES (v_chat, p_me), (v_chat, other) ON CONFLICT DO NOTHING;
  END IF;
  RETURN jsonb_build_object('chat', dm_view(p_me, v_chat));
END $$;

CREATE OR REPLACE FUNCTION public.dm_message(p_me uuid, p_id uuid) RETURNS jsonb
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT jsonb_build_object(
    'id', x.id, 'chat_id', x.chat_id, 'user_id', x.profile_id,
    'username', person_label(p.username, p.display_name), 'avatar_url', p.avatar_url,
    'message', CASE WHEN x.profile_id = p_me THEN COALESCE(x.own_content, x.content) ELSE x.content END, 'message_type', x.kind, 'media_url', x.media_url,
    'seconds', x.seconds, 'wave', x.wave, 'transcript', x.transcript,
    'created_at', x.created_at, 'edited_at', COALESCE(CASE WHEN x.profile_id = p_me THEN x.own_edited_at END, x.edited_at), 'deleted', x.deleted_at IS NOT NULL,
    'expires_at', x.expires_at, 'reply_to_id', q.id,
    'reply_to_sender_name', CASE WHEN q.id IS NOT NULL THEN person_label(qp.username, qp.display_name) END,
    'reply_to_content', CASE WHEN q.id IS NULL THEN NULL
      WHEN q.deleted_at IS NOT NULL THEN 'Nachricht gelöscht'
      WHEN q.kind = 'voice' THEN 'Sprachnachricht'
      WHEN q.kind = 'image' THEN 'Bild' WHEN q.kind = 'gif' THEN 'GIF'
      ELSE left(CASE WHEN q.profile_id = p_me THEN COALESCE(q.own_content, q.content) ELSE q.content END, 200) END,
    'reactions', COALESCE((SELECT jsonb_object_agg(g.emoji, g.names) FROM (
        SELECT r.emoji, jsonb_agg(person_label(rp.username, rp.display_name) ORDER BY r.created_at) AS names
          FROM dm_reactions r JOIN profiles rp ON rp.id = r.profile_id
         WHERE r.message_id = x.id AND NOT has_blocked(p_me, r.profile_id) GROUP BY r.emoji) g), '{}'::jsonb),
    'my_reaction', (SELECT r.emoji FROM dm_reactions r WHERE r.message_id = x.id AND r.profile_id = p_me))
  FROM dm_messages x
  LEFT JOIN profiles p ON p.id = x.profile_id
  LEFT JOIN dm_messages q ON q.id = x.reply_to_id AND q.id IN (SELECT v.id FROM dm_visible(p_me, x.chat_id) v)
  LEFT JOIN profiles qp ON qp.id = q.profile_id
  WHERE x.id = p_id AND x.id IN (SELECT v.id FROM dm_visible(p_me, x.chat_id) v)
$$;

-- Up to p_limit messages before p_before, oldest first, with the calls
-- between both people in the same time.
CREATE OR REPLACE FUNCTION public.dm_messages_of(p_me uuid, p_chat uuid, p_before timestamptz, p_limit integer)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  n integer := LEAST(GREATEST(COALESCE(p_limit, 60), 1), 200);
  v_view jsonb;
  v_list jsonb;
  v_from timestamptz;
  v_more boolean;
  other uuid := dm_other(p_me, p_chat);
  v_calls jsonb := '[]'::jsonb;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM dm_members WHERE chat_id = p_chat AND profile_id = p_me) THEN
    RETURN jsonb_build_object('error', 'Diesen Chat gibt es nicht mehr.');
  END IF;
  PERFORM dm_got(p_me, p_chat);
  SELECT jsonb_agg(dm_message(p_me, s.id) ORDER BY s.created_at), min(s.created_at)
    INTO v_list, v_from
    FROM (SELECT x.id, x.created_at FROM dm_visible(p_me, p_chat) x
           WHERE p_before IS NULL OR x.created_at < p_before
           ORDER BY x.created_at DESC LIMIT n) s;
  v_more := v_from IS NOT NULL AND EXISTS (SELECT 1 FROM dm_visible(p_me, p_chat) x WHERE x.created_at < v_from);
  IF other IS NOT NULL THEN
    SELECT COALESCE(jsonb_agg(jsonb_build_object(
        'id', c.id, 'video', c.video, 'created_at', c.created_at, 'answered_at', c.answered_at,
        'ended_at', c.ended_at, 'outgoing', c.created_by = p_me, 'status', c.status,
        'state', (SELECT y.state FROM call_members y
                   WHERE y.call_id = c.id AND y.profile_id = CASE WHEN c.created_by = p_me THEN other ELSE p_me END))
        ORDER BY c.created_at), '[]'::jsonb) INTO v_calls
      FROM (SELECT c.* FROM calls c
             WHERE c.created_by IN (p_me, other)
               AND EXISTS (SELECT 1 FROM call_members y WHERE y.call_id = c.id AND y.profile_id = p_me
                              AND y.hidden_at IS NULL)
               AND EXISTS (SELECT 1 FROM call_members y WHERE y.call_id = c.id AND y.profile_id = other)
               AND NOT EXISTS (SELECT 1 FROM call_members y WHERE y.call_id = c.id AND y.profile_id NOT IN (p_me, other))
               -- a call of somebody I blocked never reached me
               AND (c.created_by = p_me OR c.answered_at IS NOT NULL OR NOT has_blocked(p_me, other))
               AND (NOT v_more OR c.created_at >= v_from)
               AND (p_before IS NULL OR c.created_at < p_before)
               AND c.created_at > COALESCE((SELECT m.cleared_at FROM dm_members m
                                             WHERE m.chat_id = p_chat AND m.profile_id = p_me), '-infinity')
             ORDER BY c.created_at DESC LIMIT 100) c;
  END IF;
  v_view := dm_view(p_me, p_chat);
  RETURN jsonb_build_object('chat', v_view, 'messages', COALESCE(v_list, '[]'::jsonb),
                            'calls', v_calls, 'more', v_more,
                            'settings', reach_settings_of(p_me));
END $$;

-- ── 7. Writing ────────────────────────────────────────────────────────────
-- 'push' are the people whose phones get a notice.
CREATE OR REPLACE FUNCTION public.dm_send(p_me uuid, p_chat uuid, p_kind text, p_content text, p_media text,
  p_seconds integer, p_wave text, p_reply uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  c dm_chats;
  other uuid;
  v_id uuid;
  no text;
  v_held boolean := false;
  v_text text := btrim(COALESCE(p_content, ''));
BEGIN
  SELECT x.* INTO c FROM dm_chats x JOIN dm_members m ON m.chat_id = x.id AND m.profile_id = p_me WHERE x.id = p_chat;
  IF c.id IS NULL THEN RETURN jsonb_build_object('error', 'Diesen Chat gibt es nicht mehr.'); END IF;
  IF p_kind NOT IN ('text', 'image', 'gif', 'voice') OR (p_kind = 'text' AND v_text = '')
     OR (p_kind <> 'text' AND p_media IS NULL) THEN
    RETURN jsonb_build_object('error', 'Die Nachricht ist leer.');
  END IF;
  IF c.kind = 'direct' THEN
    other := dm_other(p_me, p_chat);
    no := dm_refusal(p_me, other);
    v_held := COALESCE(has_blocked(other, p_me), false);
  ELSIF call_person(p_me) IS NULL OR public.member_blocked(p_me, false) THEN
    no := 'Dein Profil kann gerade nicht schreiben.';
  END IF;
  IF no IS NOT NULL THEN RETURN jsonb_build_object('error', no); END IF;
  INSERT INTO dm_messages (chat_id, profile_id, kind, content, media_url, seconds, wave, reply_to_id, expires_at, held)
    VALUES (p_chat, p_me, p_kind, left(v_text, 4000), CASE WHEN p_kind <> 'text' THEN p_media END,
            CASE WHEN p_kind = 'voice' THEN LEAST(GREATEST(COALESCE(p_seconds, 0), 0), 600) END,
            CASE WHEN p_kind = 'voice' AND p_wave ~ '^[0-9a-f]{1,64}$' THEN p_wave END,
            (SELECT v.id FROM dm_visible(p_me, p_chat) v WHERE v.id = p_reply),
            CASE WHEN COALESCE((SELECT m.own_vanish FROM dm_members m WHERE m.chat_id = p_chat AND m.profile_id = p_me),
                               c.vanish) THEN now() + interval '24 hours' END, v_held)
    RETURNING id INTO v_id;
  RETURN jsonb_build_object('message', dm_message(p_me, v_id), 'group', c.name,
    'push', COALESCE((SELECT jsonb_agg(m.profile_id) FROM dm_members m
       WHERE m.chat_id = p_chat AND m.profile_id <> p_me AND NOT m.muted AND NOT v_held
         AND NOT has_blocked(m.profile_id, p_me)), '[]'::jsonb));
END $$;

-- Why p_me may not change anything in this chat, null when they may.
CREATE OR REPLACE FUNCTION public.dm_change_refusal(p_me uuid, p_chat uuid) RETURNS text
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT CASE WHEN call_person(p_me) IS NULL OR public.member_blocked(p_me, false)
      THEN 'Dein Profil kann gerade nicht schreiben.'
    WHEN dm_other(p_me, p_chat) IS NOT NULL THEN dm_refusal(p_me, dm_other(p_me, p_chat)) END
$$;

CREATE OR REPLACE FUNCTION public.dm_edit(p_me uuid, p_id uuid, p_content text) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_text text := left(btrim(COALESCE(p_content, '')), 4000);
  no text;
  v_quiet boolean;
BEGIN
  IF v_text = '' THEN RETURN jsonb_build_object('error', 'Die Nachricht ist leer.'); END IF;
  SELECT dm_change_refusal(p_me, x.chat_id), NOT x.held AND COALESCE(has_blocked(dm_other(p_me, x.chat_id), p_me), false)
    INTO no, v_quiet FROM dm_messages x WHERE x.id = p_id AND x.profile_id = p_me;
  IF no IS NOT NULL THEN RETURN jsonb_build_object('error', no); END IF;
  -- After a block nothing new reaches the other person, also not this way.
  UPDATE dm_messages x SET content = CASE WHEN v_quiet THEN x.content ELSE v_text END,
         own_content = CASE WHEN v_quiet THEN v_text END,
         own_edited_at = CASE WHEN v_quiet THEN now() END,
         edited_at = CASE WHEN v_quiet THEN x.edited_at ELSE now() END
   WHERE x.id = p_id AND x.profile_id = p_me AND x.kind = 'text' AND x.deleted_at IS NULL
     AND EXISTS (SELECT 1 FROM dm_members m WHERE m.chat_id = x.chat_id AND m.profile_id = p_me);
  IF NOT FOUND THEN RETURN jsonb_build_object('error', 'Ändern kannst du nur deine eigenen Texte.'); END IF;
  RETURN jsonb_build_object('message', dm_message(p_me, p_id));
END $$;

-- True when no other message uses this file.
CREATE OR REPLACE FUNCTION public.dm_file_free(p_url text) RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT p_url IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dm_messages x WHERE x.media_url = p_url)
$$;

-- Deletes my message for everybody. 'file' may leave the storage.
CREATE OR REPLACE FUNCTION public.dm_delete(p_me uuid, p_id uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_file text;
BEGIN
  SELECT x.media_url INTO v_file FROM dm_messages x
   WHERE x.id = p_id AND x.profile_id = p_me AND x.kind <> 'info' FOR UPDATE;
  IF NOT FOUND THEN RETURN jsonb_build_object('error', 'Löschen kannst du nur deine eigenen Nachrichten.'); END IF;
  UPDATE dm_messages SET content = '', own_content = NULL, own_edited_at = NULL, media_url = NULL, wave = NULL, transcript = NULL, seconds = NULL,
         deleted_at = COALESCE(deleted_at, now())
   WHERE id = p_id;
  DELETE FROM dm_reactions WHERE message_id = p_id;
  RETURN jsonb_build_object('ok', true, 'file', CASE WHEN dm_file_free(v_file) THEN v_file END);
END $$;

-- One reaction per person; the same one again takes it back.
CREATE OR REPLACE FUNCTION public.dm_react(p_me uuid, p_id uuid, p_emoji text) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_chat uuid; no text;
BEGIN
  SELECT x.chat_id INTO v_chat FROM dm_messages x WHERE x.id = p_id AND x.deleted_at IS NULL AND x.kind <> 'info';
  IF v_chat IS NULL OR dm_message(p_me, p_id) IS NULL THEN
    RETURN jsonb_build_object('error', 'Diese Nachricht gibt es nicht mehr.');
  END IF;
  no := dm_change_refusal(p_me, v_chat);
  IF no IS NOT NULL THEN RETURN jsonb_build_object('error', no); END IF;
  DELETE FROM dm_reactions WHERE message_id = p_id AND profile_id = p_me AND emoji = p_emoji;
  IF NOT FOUND THEN
    INSERT INTO dm_reactions (message_id, profile_id, chat_id, emoji) VALUES (p_id, p_me, v_chat, p_emoji)
      ON CONFLICT (message_id, profile_id) DO UPDATE SET emoji = EXCLUDED.emoji, created_at = now();
  END IF;
  RETURN jsonb_build_object('message', dm_message(p_me, p_id));
END $$;

CREATE OR REPLACE FUNCTION public.dm_read(p_me uuid, p_chat uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_at timestamptz;
BEGIN
  SELECT max(x.created_at) INTO v_at FROM dm_visible(p_me, p_chat) x WHERE x.profile_id IS DISTINCT FROM p_me;
  IF v_at IS NOT NULL THEN
    UPDATE dm_members SET last_read_at = v_at
     WHERE chat_id = p_chat AND profile_id = p_me AND last_read_at < v_at;
    PERFORM dm_got(p_me, p_chat);
    IF (reach_settings_of(p_me)->>'read_ticks')::boolean THEN
      UPDATE dm_receipts SET read_at = v_at
       WHERE chat_id = p_chat AND profile_id = p_me AND (read_at IS NULL OR read_at < v_at);
    END IF;
  END IF;
  RETURN dm_badge(p_me);
END $$;

-- Vanishing messages count for the whole chat, silence only for me.
CREATE OR REPLACE FUNCTION public.dm_chat_set(p_me uuid, p_chat uuid, p_set jsonb) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_on boolean;
  v_quiet boolean;
  no text;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM dm_members WHERE chat_id = p_chat AND profile_id = p_me) THEN
    RETURN jsonb_build_object('error', 'Diesen Chat gibt es nicht mehr.');
  END IF;
  IF jsonb_typeof(p_set->'muted') = 'boolean' THEN
    UPDATE dm_members SET muted = (p_set->>'muted')::boolean WHERE chat_id = p_chat AND profile_id = p_me;
  END IF;
  IF jsonb_typeof(p_set->'vanish') = 'boolean' THEN
    v_on := (p_set->>'vanish')::boolean;
    no := dm_change_refusal(p_me, p_chat);
    IF no IS NOT NULL THEN RETURN jsonb_build_object('error', no); END IF;
    v_quiet := COALESCE(has_blocked(dm_other(p_me, p_chat), p_me), false);
    IF v_on <> (SELECT COALESCE(m.own_vanish, c.vanish) FROM dm_chats c
                  JOIN dm_members m ON m.chat_id = c.id AND m.profile_id = p_me WHERE c.id = p_chat) THEN
      IF v_quiet THEN
        UPDATE dm_members SET own_vanish = v_on WHERE chat_id = p_chat AND profile_id = p_me;
      ELSE
        UPDATE dm_chats SET vanish = v_on WHERE id = p_chat;
        UPDATE dm_members SET own_vanish = NULL WHERE chat_id = p_chat;
      END IF;
      INSERT INTO dm_messages (chat_id, profile_id, kind, content, held) VALUES (p_chat, p_me, 'info',
        CASE WHEN v_on THEN 'Neue Nachrichten verschwinden ab jetzt nach 24 Stunden.'
             ELSE 'Neue Nachrichten bleiben ab jetzt erhalten.' END, v_quiet);
    END IF;
  END IF;
  RETURN jsonb_build_object('chat', dm_view(p_me, p_chat));
END $$;

-- Empties the chat only for me.
CREATE OR REPLACE FUNCTION public.dm_clear(p_me uuid, p_chat uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  UPDATE dm_members SET cleared_at = clock_timestamp(), last_read_at = clock_timestamp()
   WHERE chat_id = p_chat AND profile_id = p_me;
  RETURN jsonb_build_object('ok', FOUND);
END $$;

-- ── 8. Groups of friends ──────────────────────────────────────────────────
CREATE OR REPLACE FUNCTION public.dm_group_friends(p_me uuid, p_ids uuid[]) RETURNS uuid[]
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT COALESCE(array_agg(DISTINCT t), '{}') FROM unnest(COALESCE(p_ids, '{}')) t
   WHERE are_friends(p_me, t) AND dm_refusal(p_me, t) IS NULL AND NOT has_blocked(t, p_me)
$$;

CREATE OR REPLACE FUNCTION public.dm_group_create(p_me uuid, p_name text, p_members uuid[]) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_name text := btrim(COALESCE(p_name, ''));
  v_new uuid[] := dm_group_friends(p_me, p_members);
  v_chat uuid;
BEGIN
  IF call_person(p_me) IS NULL OR public.member_blocked(p_me, false) THEN
    RETURN jsonb_build_object('error', 'Dein Profil kann gerade keine Gruppe anlegen.');
  END IF;
  IF char_length(v_name) NOT BETWEEN 1 AND 60 THEN
    RETURN jsonb_build_object('error', 'Der Name braucht 1 bis 60 Zeichen.');
  END IF;
  IF cardinality(v_new) = 0 THEN
    RETURN jsonb_build_object('error', 'Wähle mindestens eine Person aus deiner Freundesliste.');
  END IF;
  IF cardinality(v_new) > 7 THEN RETURN jsonb_build_object('error', 'Höchstens 8 Personen in einer Gruppe.'); END IF;
  IF (SELECT count(*) FROM dm_members WHERE profile_id = p_me AND role = 'owner') >= 30 THEN
    RETURN jsonb_build_object('error', 'Du hast schon 30 eigene Gruppen. Verlasse zuerst eine.');
  END IF;
  INSERT INTO dm_chats (kind, name, created_by) VALUES ('group', v_name, p_me) RETURNING id INTO v_chat;
  INSERT INTO dm_members (chat_id, profile_id, role) VALUES (v_chat, p_me, 'owner');
  INSERT INTO dm_members (chat_id, profile_id) SELECT v_chat, t FROM unnest(v_new) t;
  INSERT INTO dm_messages (chat_id, profile_id, kind, content) VALUES (v_chat, p_me, 'info',
    (call_person(p_me)->>'name') || ' hat die Gruppe angelegt.');
  RETURN jsonb_build_object('chat', dm_view(p_me, v_chat), 'push', to_jsonb(v_new));
END $$;

-- Rename, add friends, remove somebody: only whoever leads the group.
CREATE OR REPLACE FUNCTION public.dm_group_change(p_me uuid, p_chat uuid, p_name text, p_add uuid[], p_remove uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_name text := NULLIF(left(btrim(COALESCE(p_name, '')), 60), '');
  v_new uuid[];
  v_who text;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM dm_members WHERE chat_id = p_chat AND profile_id = p_me AND role = 'owner') THEN
    RETURN jsonb_build_object('error', 'Das kann nur, wer die Gruppe leitet.');
  END IF;
  IF call_person(p_me) IS NULL OR public.member_blocked(p_me, false) THEN
    RETURN jsonb_build_object('error', 'Dein Profil kann gerade keine Gruppe ändern.');
  END IF;
  IF v_name IS NOT NULL THEN
    UPDATE dm_chats SET name = v_name WHERE id = p_chat AND kind = 'group' AND name <> v_name;
    IF FOUND THEN
      INSERT INTO dm_messages (chat_id, profile_id, kind, content)
        VALUES (p_chat, p_me, 'info', 'Die Gruppe heißt jetzt „' || v_name || '“.');
    END IF;
  END IF;
  SELECT COALESCE(array_agg(t), '{}') INTO v_new FROM unnest(dm_group_friends(p_me, p_add)) t
   WHERE NOT EXISTS (SELECT 1 FROM dm_members m WHERE m.chat_id = p_chat AND m.profile_id = t);
  IF cardinality(COALESCE(p_add, '{}')) > 0 AND cardinality(v_new) = 0 THEN
    RETURN jsonb_build_object('error', 'Diese Person ist schon dabei oder gerade nicht erreichbar.');
  END IF;
  IF cardinality(v_new) > 0 THEN
    IF (SELECT count(*) FROM dm_members WHERE chat_id = p_chat) + cardinality(v_new) > 8 THEN
      RETURN jsonb_build_object('error', 'Höchstens 8 Personen in einer Gruppe.');
    END IF;
    INSERT INTO dm_members (chat_id, profile_id) SELECT p_chat, t FROM unnest(v_new) t;
    INSERT INTO dm_messages (chat_id, profile_id, kind, content)
      SELECT p_chat, p_me, 'info', (call_person(t)->>'name') || ' ist jetzt dabei.' FROM unnest(v_new) t;
  END IF;
  IF p_remove IS NOT NULL AND p_remove <> p_me THEN
    v_who := call_person(p_remove)->>'name';
    DELETE FROM dm_members WHERE chat_id = p_chat AND profile_id = p_remove;
    IF FOUND THEN
      INSERT INTO dm_messages (chat_id, profile_id, kind, content)
        VALUES (p_chat, p_me, 'info', COALESCE(v_who, 'Mitglied') || ' ist nicht mehr dabei.');
    END IF;
  END IF;
  RETURN jsonb_build_object('chat', dm_view(p_me, p_chat), 'push', to_jsonb(v_new));
END $$;

CREATE OR REPLACE FUNCTION public.dm_group_leave(p_me uuid, p_chat uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_files jsonb := '[]'::jsonb;
BEGIN
  DELETE FROM dm_members m USING dm_chats c
   WHERE c.id = m.chat_id AND c.kind = 'group' AND m.chat_id = p_chat AND m.profile_id = p_me;
  IF NOT FOUND THEN RETURN jsonb_build_object('error', 'Diese Gruppe gibt es nicht mehr.'); END IF;
  IF NOT EXISTS (SELECT 1 FROM dm_members WHERE chat_id = p_chat) THEN
    SELECT COALESCE(jsonb_agg(DISTINCT x.media_url), '[]'::jsonb) INTO v_files FROM dm_messages x
     WHERE x.chat_id = p_chat AND x.media_url IS NOT NULL
       AND NOT EXISTS (SELECT 1 FROM dm_messages y WHERE y.media_url = x.media_url AND y.chat_id <> p_chat);
    DELETE FROM dm_chats WHERE id = p_chat;
  ELSE
    INSERT INTO dm_messages (chat_id, profile_id, kind, content)
      VALUES (p_chat, p_me, 'info', COALESCE(call_person(p_me)->>'name', 'Mitglied') || ' hat die Gruppe verlassen.');
    IF NOT EXISTS (SELECT 1 FROM dm_members WHERE chat_id = p_chat AND role = 'owner') THEN
      UPDATE dm_members SET role = 'owner' WHERE chat_id = p_chat AND profile_id =
        (SELECT profile_id FROM dm_members WHERE chat_id = p_chat ORDER BY joined_at, profile_id LIMIT 1);
    END IF;
  END IF;
  RETURN jsonb_build_object('ok', true, 'files', v_files);
END $$;

-- When a block ends, both have one setting for vanishing messages again.
CREATE OR REPLACE FUNCTION public.dm_unblocked() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
BEGIN
  UPDATE public.dm_members m SET own_vanish = NULL FROM public.dm_chats c
   WHERE c.id = m.chat_id AND m.own_vanish IS NOT NULL AND m.profile_id = OLD.blocked
     AND c.pair = LEAST(OLD.blocker, OLD.blocked)::text || ':' || GREATEST(OLD.blocker, OLD.blocked)::text;
  RETURN OLD;
END $$;
REVOKE ALL ON FUNCTION public.dm_unblocked() FROM PUBLIC, anon, authenticated;
DROP TRIGGER IF EXISTS dm_unblocked ON public.user_blocks;
CREATE TRIGGER dm_unblocked AFTER DELETE ON public.user_blocks
  FOR EACH ROW EXECUTE FUNCTION public.dm_unblocked();

-- ── 9. Report, text of a voice message, tidying ───────────────────────────
CREATE OR REPLACE FUNCTION public.dm_report(p_me uuid, p_id uuid, p_code text, p_note text) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE x dm_messages; m jsonb := dm_message(p_me, p_id);
BEGIN
  SELECT * INTO x FROM dm_messages WHERE id = p_id;
  IF m IS NULL OR x.deleted_at IS NOT NULL OR x.kind = 'info' THEN
    RETURN jsonb_build_object('error', 'Diese Nachricht gibt es nicht mehr.');
  END IF;
  IF x.profile_id = p_me THEN RETURN jsonb_build_object('error', 'Das ist deine eigene Nachricht.'); END IF;
  IF EXISTS (SELECT 1 FROM reported_messages r
              WHERE r.message_id = p_id::text AND r.reporter_id = p_me::text AND r.status = 'open') THEN
    RETURN jsonb_build_object('ok', true, 'already', true);
  END IF;
  INSERT INTO reported_messages (message_id, room_id, reporter_id, reporter_name, target_user, author_id,
      reason, notes, content_snapshot, message_created_at)
    VALUES (p_id::text, 'Direktnachricht', p_me::text, call_person(p_me)->>'name', m->>'username',
      x.profile_id::text, COALESCE(NULLIF(p_code, ''), 'other'), NULLIF(left(btrim(COALESCE(p_note, '')), 500), ''),
      left(concat_ws(E'\n', CASE x.kind WHEN 'voice' THEN 'Sprachnachricht' WHEN 'image' THEN 'Bild' WHEN 'gif' THEN 'GIF' END,
        NULLIF(x.content, ''), x.transcript, x.media_url), 4000), x.created_at);
  RETURN jsonb_build_object('ok', true);
END $$;

-- The text when it exists; else one of p_limit uses of today is taken and
-- the file is named.
CREATE OR REPLACE FUNCTION public.dm_transcript_take(p_me uuid, p_id uuid, p_limit integer) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  m jsonb := dm_message(p_me, p_id);
  v_day date := (now() AT TIME ZONE 'Europe/Berlin')::date;
  v_n integer;
BEGIN
  IF m IS NULL OR m->>'message_type' <> 'voice' OR m->>'media_url' IS NULL THEN
    RETURN jsonb_build_object('error', 'Diese Sprachnachricht gibt es nicht mehr.');
  END IF;
  IF m->>'transcript' IS NOT NULL THEN RETURN jsonb_build_object('transcript', m->>'transcript'); END IF;
  INSERT INTO dm_transcript_use AS u (profile_id, day, n) VALUES (p_me, v_day, 1)
    ON CONFLICT (profile_id, day) DO UPDATE SET n = u.n + 1 WHERE u.n < p_limit
    RETURNING u.n INTO v_n;
  IF v_n IS NULL THEN
    RETURN jsonb_build_object('error', 'Für heute sind deine ' || p_limit || ' Umwandlungen in Text verbraucht. Morgen geht es weiter.');
  END IF;
  RETURN jsonb_build_object('url', m->>'media_url');
END $$;

CREATE OR REPLACE FUNCTION public.dm_transcript_save(p_me uuid, p_id uuid, p_text text) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  IF p_text IS NULL THEN
    -- it did not work: the use is given back
    UPDATE dm_transcript_use SET n = GREATEST(n - 1, 0)
     WHERE profile_id = p_me AND day = (now() AT TIME ZONE 'Europe/Berlin')::date;
  ELSIF dm_message(p_me, p_id) IS NOT NULL THEN
    UPDATE dm_messages SET transcript = left(p_text, 8000) WHERE id = p_id AND deleted_at IS NULL;
  END IF;
  RETURN jsonb_build_object('ok', true);
END $$;

-- Vanished messages go for good. Answers the files that can leave the storage.
CREATE OR REPLACE FUNCTION public.dm_tidy() RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE v_files text[];
BEGIN
  WITH gone AS (DELETE FROM dm_messages WHERE id IN (
      SELECT id FROM dm_messages WHERE expires_at < now() ORDER BY expires_at LIMIT 200) RETURNING media_url)
  SELECT array_agg(DISTINCT media_url) FILTER (WHERE media_url IS NOT NULL) INTO v_files FROM gone;
  DELETE FROM dm_transcript_use WHERE day < current_date - 7;
  DELETE FROM dm_chats c WHERE NOT EXISTS (SELECT 1 FROM dm_members m WHERE m.chat_id = c.id);
  RETURN COALESCE((SELECT jsonb_agg(f) FROM unnest(v_files) f WHERE dm_file_free(f)), '[]'::jsonb);
END $$;

-- ── 10. Only the worker calls these functions ─────────────────────────────
DO $$
DECLARE f text;
BEGIN
  FOR f IN SELECT p.oid::regprocedure::text FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
            WHERE n.nspname = 'public' AND p.proname IN (
              'person_seen', 'person_shown', 'are_friends', 'friend_state', 'friend_person', 'reach_settings_of', 'friend_list',
              'friend_find', 'friend_ask', 'friend_answer', 'friend_remove', 'reach_settings_set', 'reach_allowed',
              'dm_refusal', 'dm_other', 'dm_visible', 'dm_view', 'dm_got', 'dm_list', 'dm_badge', 'dm_open',
              'dm_message', 'dm_messages_of', 'dm_send', 'dm_change_refusal', 'dm_edit', 'dm_file_free', 'dm_delete', 'dm_react',
              'dm_read', 'dm_chat_set', 'dm_clear', 'dm_group_friends', 'dm_group_create', 'dm_group_change',
              'dm_group_leave', 'dm_report', 'dm_transcript_take', 'dm_transcript_save', 'dm_tidy') LOOP
    EXECUTE format('REVOKE ALL ON FUNCTION %s FROM PUBLIC, anon, authenticated', f);
    EXECUTE format('GRANT EXECUTE ON FUNCTION %s TO service_role', f);
  END LOOP;
END $$;
