-- v197: Private chat rooms (Weltenbibliothek 7.0, point 100).
-- Small rooms only for invited members. Nobody is added without consent:
-- the owner invites, the invited person accepts or declines. Only members
-- who accepted can read a room, its member list and its messages (RLS with
-- auth.uid()). Moderation (is_banned, member_blocked) is respected. Writing goes through
-- the worker, which checks the person and calls the functions below with
-- the service role. Like the live chat, messages disappear after 6 hours.
-- Idempotent.

CREATE TABLE IF NOT EXISTS public.private_rooms (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL CHECK (char_length(name) BETWEEN 1 AND 60),
  world text NOT NULL DEFAULT 'materie'
    CHECK (world IN ('materie', 'energie', 'vorhang', 'ursprung')),
  created_by uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.private_room_members (
  room_id uuid NOT NULL REFERENCES public.private_rooms(id) ON DELETE CASCADE,
  profile_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  role text NOT NULL DEFAULT 'member' CHECK (role IN ('owner', 'member')),
  -- 'invited' until the person accepts; only 'accepted' members read.
  status text NOT NULL DEFAULT 'invited' CHECK (status IN ('invited', 'accepted')),
  added_by uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  joined_at timestamptz NOT NULL DEFAULT now(),
  last_read_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (room_id, profile_id)
);
CREATE INDEX IF NOT EXISTS private_room_members_profile_idx
  ON public.private_room_members (profile_id);

CREATE TABLE IF NOT EXISTS public.private_room_messages (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  room_id uuid NOT NULL REFERENCES public.private_rooms(id) ON DELETE CASCADE,
  profile_id uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  content text NOT NULL DEFAULT '' CHECK (char_length(content) <= 2000),
  message_type text NOT NULL DEFAULT 'text' CHECK (message_type IN ('text', 'image', 'voice')),
  media_url text CHECK (media_url IS NULL OR media_url ~ '^https://[^/]+/api/media/file/(media|voice)/'),
  reply_to_id uuid REFERENCES public.private_room_messages(id) ON DELETE SET NULL,
  reply_to_content text CHECK (reply_to_content IS NULL OR char_length(reply_to_content) <= 280),
  reply_to_sender_name text CHECK (reply_to_sender_name IS NULL OR char_length(reply_to_sender_name) <= 60),
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS private_room_messages_room_idx
  ON public.private_room_messages (room_id, created_at DESC);

ALTER TABLE public.private_rooms ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.private_room_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.private_room_messages ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.private_rooms FROM anon, authenticated;
REVOKE ALL ON public.private_room_members FROM anon, authenticated;
REVOKE ALL ON public.private_room_messages FROM anon, authenticated;
-- Members may read (needed for live updates); nobody writes directly.
GRANT SELECT ON public.private_rooms TO authenticated;
GRANT SELECT ON public.private_room_members TO authenticated;
GRANT SELECT ON public.private_room_messages TO authenticated;

-- Membership check without recursive RLS.
CREATE OR REPLACE FUNCTION public.private_room_is_member(p_room uuid, p_profile uuid)
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT p_profile IS NOT NULL AND EXISTS (
    SELECT 1 FROM private_room_members m
     WHERE m.room_id = p_room AND m.profile_id = p_profile AND m.status = 'accepted')
$$;
REVOKE ALL ON FUNCTION public.private_room_is_member(uuid, uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.private_room_is_member(uuid, uuid) TO authenticated, service_role;

DROP POLICY IF EXISTS private_rooms_member_read ON public.private_rooms;
CREATE POLICY private_rooms_member_read ON public.private_rooms
  FOR SELECT TO authenticated
  USING (public.private_room_is_member(id, (SELECT auth.uid())));

DROP POLICY IF EXISTS private_room_members_member_read ON public.private_room_members;
CREATE POLICY private_room_members_member_read ON public.private_room_members
  FOR SELECT TO authenticated
  USING (public.private_room_is_member(room_id, (SELECT auth.uid())));

DROP POLICY IF EXISTS private_room_messages_member_read ON public.private_room_messages;
CREATE POLICY private_room_messages_member_read ON public.private_room_messages
  FOR SELECT TO authenticated
  USING (public.private_room_is_member(room_id, (SELECT auth.uid())));

DO $$ BEGIN
  IF EXISTS (SELECT 1 FROM pg_publication WHERE pubname = 'supabase_realtime')
     AND NOT EXISTS (SELECT 1 FROM pg_publication_tables
                     WHERE pubname = 'supabase_realtime' AND schemaname = 'public'
                       AND tablename = 'private_room_messages') THEN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.private_room_messages;
  END IF;
END $$;

-- Messages older than 6 hours go, like in the live chat; empty rooms
-- without members go too.
CREATE OR REPLACE FUNCTION public.private_rooms_tidy() RETURNS void
LANGUAGE sql SECURITY DEFINER SET search_path = public AS $$
  DELETE FROM private_room_messages WHERE created_at < now() - interval '6 hours';
  DELETE FROM private_rooms r
   WHERE NOT EXISTS (SELECT 1 FROM private_room_members m
                      WHERE m.room_id = r.id AND m.status = 'accepted');
$$;

-- Who may be invited: an existing profile that is not banned or blocked.
CREATE OR REPLACE FUNCTION public.private_room_person_ok(p_id uuid) RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT EXISTS (SELECT 1 FROM profiles p WHERE p.id = p_id AND NOT COALESCE(p.is_banned, false))
     AND NOT public.member_blocked(p_id, false)
$$;

CREATE OR REPLACE FUNCTION public.private_room_view(p_me uuid, p_room uuid) RETURNS jsonb
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT jsonb_build_object(
    'id', r.id, 'name', r.name, 'world', r.world, 'created_at', r.created_at,
    'my_role', (SELECT m.role FROM private_room_members m WHERE m.room_id = r.id AND m.profile_id = p_me),
    'members', COALESCE((
      SELECT jsonb_agg(jsonb_build_object(
               'id', m.profile_id, 'role', m.role, 'status', m.status,
               'name', COALESCE(NULLIF(p.username, ''), 'Mitglied'), 'avatar', p.avatar_url)
             ORDER BY m.joined_at)
        FROM private_room_members m JOIN profiles p ON p.id = m.profile_id
       WHERE m.room_id = r.id), '[]'::jsonb),
    'last', (SELECT jsonb_build_object('text', left(x.content, 120), 'type', x.message_type, 'at', x.created_at)
               FROM private_room_messages x WHERE x.room_id = r.id
              ORDER BY x.created_at DESC LIMIT 1),
    'unread', (SELECT count(*) FROM private_room_messages x
                WHERE x.room_id = r.id AND x.profile_id IS DISTINCT FROM p_me
                  AND x.created_at > (SELECT m.last_read_at FROM private_room_members m
                                       WHERE m.room_id = r.id AND m.profile_id = p_me)))
  FROM private_rooms r
  WHERE r.id = p_room AND private_room_is_member(r.id, p_me)
$$;

CREATE OR REPLACE FUNCTION public.private_room_list(p_me uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  PERFORM private_rooms_tidy();
  RETURN COALESCE((
    SELECT jsonb_agg(v ORDER BY COALESCE((v->'last'->>'at')::timestamptz, (v->>'created_at')::timestamptz) DESC)
      FROM (SELECT private_room_view(p_me, m.room_id) AS v
              FROM private_room_members m
             WHERE m.profile_id = p_me AND m.status = 'accepted') s
     WHERE v IS NOT NULL), '[]'::jsonb);
END $$;

CREATE OR REPLACE FUNCTION public.private_room_create(p_me uuid, p_name text, p_world text, p_members uuid[])
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_room uuid;
  v_members uuid[];
  v_name text := btrim(COALESCE(p_name, ''));
BEGIN
  IF NOT private_room_person_ok(p_me) THEN
    RETURN jsonb_build_object('error', 'Dein Profil kann gerade keine Räume anlegen.');
  END IF;
  IF char_length(v_name) < 1 OR char_length(v_name) > 60 THEN
    RETURN jsonb_build_object('error', 'Der Name braucht 1 bis 60 Zeichen.');
  END IF;
  IF (SELECT count(*) FROM private_room_members WHERE profile_id = p_me AND role = 'owner') >= 20 THEN
    RETURN jsonb_build_object('error', 'Du hast schon 20 eigene Räume. Verlasse zuerst einen.');
  END IF;
  SELECT array_agg(DISTINCT t) INTO v_members
    FROM unnest(COALESCE(p_members, '{}')) t
   WHERE t <> p_me AND private_room_person_ok(t);
  IF COALESCE(array_length(v_members, 1), 0) > 19 THEN
    RETURN jsonb_build_object('error', 'Höchstens 20 Personen in einem Raum.');
  END IF;
  INSERT INTO private_rooms (name, world, created_by)
    VALUES (v_name, CASE WHEN p_world IN ('materie', 'energie', 'vorhang', 'ursprung') THEN p_world ELSE 'materie' END, p_me)
    RETURNING id INTO v_room;
  INSERT INTO private_room_members (room_id, profile_id, role, status, added_by)
    VALUES (v_room, p_me, 'owner', 'accepted', NULL);
  -- Everybody else only gets an invitation.
  INSERT INTO private_room_members (room_id, profile_id, role, status, added_by)
    SELECT v_room, t, 'member', 'invited', p_me FROM unnest(COALESCE(v_members, '{}')) t
    ON CONFLICT DO NOTHING;
  RETURN jsonb_build_object('room', private_room_view(p_me, v_room), 'invited', to_jsonb(COALESCE(v_members, '{}')));
END $$;

CREATE OR REPLACE FUNCTION public.private_room_invite(p_me uuid, p_room uuid, p_members uuid[])
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_new uuid[];
  v_count integer;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM private_room_members
                  WHERE room_id = p_room AND profile_id = p_me
                    AND role = 'owner' AND status = 'accepted') THEN
    RETURN jsonb_build_object('error', 'Nur wer den Raum angelegt hat, kann einladen.');
  END IF;
  IF NOT private_room_person_ok(p_me) THEN
    RETURN jsonb_build_object('error', 'Dein Profil kann gerade niemanden einladen.');
  END IF;
  SELECT array_agg(DISTINCT t) INTO v_new
    FROM unnest(COALESCE(p_members, '{}')) t
   WHERE t <> p_me AND private_room_person_ok(t)
     AND NOT EXISTS (SELECT 1 FROM private_room_members m WHERE m.room_id = p_room AND m.profile_id = t);
  IF COALESCE(array_length(v_new, 1), 0) = 0 THEN
    RETURN jsonb_build_object('error', 'Diese Person ist schon eingeladen oder nicht erreichbar.');
  END IF;
  SELECT count(*) INTO v_count FROM private_room_members WHERE room_id = p_room;
  IF v_count + array_length(v_new, 1) > 20 THEN
    RETURN jsonb_build_object('error', 'Höchstens 20 Personen in einem Raum.');
  END IF;
  INSERT INTO private_room_members (room_id, profile_id, role, status, added_by)
    SELECT p_room, t, 'member', 'invited', p_me FROM unnest(v_new) t ON CONFLICT DO NOTHING;
  RETURN jsonb_build_object('room', private_room_view(p_me, p_room), 'invited', to_jsonb(v_new));
END $$;

CREATE OR REPLACE FUNCTION public.private_room_leave(p_me uuid, p_room uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_role text;
BEGIN
  SELECT role INTO v_role FROM private_room_members WHERE room_id = p_room AND profile_id = p_me;
  IF v_role IS NULL THEN
    RETURN jsonb_build_object('ok', true);
  END IF;
  DELETE FROM private_room_members WHERE room_id = p_room AND profile_id = p_me;
  IF v_role = 'owner' THEN
    -- The longest member takes over the room.
    UPDATE private_room_members SET role = 'owner'
     WHERE (room_id, profile_id) = (
       SELECT room_id, profile_id FROM private_room_members
        WHERE room_id = p_room AND status = 'accepted' ORDER BY joined_at LIMIT 1);
  END IF;
  DELETE FROM private_rooms r WHERE r.id = p_room
    AND NOT EXISTS (SELECT 1 FROM private_room_members m
                     WHERE m.room_id = r.id AND m.status = 'accepted');
  RETURN jsonb_build_object('ok', true);
END $$;

-- The owner can take a person out of the room.
CREATE OR REPLACE FUNCTION public.private_room_remove(p_me uuid, p_room uuid, p_member uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM private_room_members
                  WHERE room_id = p_room AND profile_id = p_me AND role = 'owner'
                    AND status = 'accepted') THEN
    RETURN jsonb_build_object('error', 'Nur wer den Raum angelegt hat, kann Personen entfernen.');
  END IF;
  IF p_member = p_me THEN
    RETURN jsonb_build_object('error', 'Verlasse den Raum stattdessen.');
  END IF;
  DELETE FROM private_room_members WHERE room_id = p_room AND profile_id = p_member;
  RETURN jsonb_build_object('room', private_room_view(p_me, p_room));
END $$;

-- Open invitations for me: room, who invited, how many are in it.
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
$$;

-- Accept or decline an invitation. Declining removes it.
CREATE OR REPLACE FUNCTION public.private_room_respond(p_me uuid, p_room uuid, p_accept boolean)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM private_room_members
                  WHERE room_id = p_room AND profile_id = p_me AND status = 'invited') THEN
    RETURN jsonb_build_object('error', 'Diese Einladung gibt es nicht mehr.');
  END IF;
  IF NOT COALESCE(p_accept, false) THEN
    DELETE FROM private_room_members WHERE room_id = p_room AND profile_id = p_me;
    RETURN jsonb_build_object('ok', true);
  END IF;
  IF NOT private_room_person_ok(p_me) THEN
    RETURN jsonb_build_object('error', 'Dein Profil kann gerade keinem Raum beitreten.');
  END IF;
  UPDATE private_room_members SET status = 'accepted', joined_at = now(), last_read_at = now()
   WHERE room_id = p_room AND profile_id = p_me;
  RETURN jsonb_build_object('room', private_room_view(p_me, p_room));
END $$;

CREATE OR REPLACE FUNCTION public.private_room_message_json(p_id uuid) RETURNS jsonb
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT jsonb_build_object(
    'id', x.id, 'room_id', x.room_id, 'user_id', x.profile_id,
    'username', COALESCE(NULLIF(p.username, ''), 'Mitglied'), 'avatar_url', p.avatar_url,
    'content', x.content, 'message', x.content, 'message_type', x.message_type,
    'media_url', x.media_url, 'reply_to_id', x.reply_to_id,
    'reply_to_content', x.reply_to_content, 'reply_to_sender_name', x.reply_to_sender_name,
    'created_at', x.created_at)
  FROM private_room_messages x LEFT JOIN profiles p ON p.id = x.profile_id
  WHERE x.id = p_id
$$;

CREATE OR REPLACE FUNCTION public.private_room_messages_of(p_me uuid, p_room uuid, p_limit integer)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  IF NOT private_room_is_member(p_room, p_me) THEN
    RETURN jsonb_build_object('error', 'Diesen Raum gibt es nicht mehr.');
  END IF;
  PERFORM private_rooms_tidy();
  UPDATE private_room_members SET last_read_at = now() WHERE room_id = p_room AND profile_id = p_me;
  RETURN jsonb_build_object(
    'room', private_room_view(p_me, p_room),
    'messages', COALESCE((
      SELECT jsonb_agg(private_room_message_json(s.id) ORDER BY s.created_at)
        FROM (SELECT id, created_at FROM private_room_messages
               WHERE room_id = p_room ORDER BY created_at DESC
               LIMIT LEAST(GREATEST(COALESCE(p_limit, 100), 1), 300)) s), '[]'::jsonb));
END $$;

CREATE OR REPLACE FUNCTION public.private_room_send(
  p_me uuid, p_room uuid, p_content text, p_type text, p_media_url text, p_reply_to uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_id uuid;
  v_type text := CASE WHEN p_type IN ('image', 'voice') THEN p_type ELSE 'text' END;
  v_text text := left(btrim(COALESCE(p_content, '')), 2000);
  v_reply private_room_messages%ROWTYPE;
  v_reply_name text;
BEGIN
  IF NOT private_room_is_member(p_room, p_me) THEN
    RETURN jsonb_build_object('error', 'Diesen Raum gibt es nicht mehr.');
  END IF;
  IF public.member_blocked(p_me, false) THEN
    RETURN jsonb_build_object('error', 'Du kannst gerade keine Nachrichten schreiben.');
  END IF;
  IF v_type = 'text' AND v_text = '' THEN
    RETURN jsonb_build_object('error', 'Die Nachricht ist leer.');
  END IF;
  IF v_type <> 'text' AND (p_media_url IS NULL
      OR p_media_url !~ '^https://[^/]+/api/media/file/(media|voice)/') THEN
    RETURN jsonb_build_object('error', 'Die Datei fehlt.');
  END IF;
  IF p_reply_to IS NOT NULL THEN
    SELECT * INTO v_reply FROM private_room_messages WHERE id = p_reply_to AND room_id = p_room;
    IF FOUND THEN
      SELECT COALESCE(NULLIF(username, ''), 'Mitglied') INTO v_reply_name FROM profiles WHERE id = v_reply.profile_id;
    END IF;
  END IF;
  INSERT INTO private_room_messages (room_id, profile_id, content, message_type, media_url,
                                     reply_to_id, reply_to_content, reply_to_sender_name)
    VALUES (p_room, p_me, v_text, v_type, CASE WHEN v_type = 'text' THEN NULL ELSE p_media_url END,
            v_reply.id, left(v_reply.content, 280), left(v_reply_name, 60))
    RETURNING id INTO v_id;
  UPDATE private_room_members SET last_read_at = now() WHERE room_id = p_room AND profile_id = p_me;
  RETURN jsonb_build_object('message', private_room_message_json(v_id));
END $$;

CREATE OR REPLACE FUNCTION public.private_room_delete_message(p_me uuid, p_message uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  DELETE FROM private_room_messages WHERE id = p_message AND profile_id = p_me;
  IF NOT FOUND THEN
    RETURN jsonb_build_object('error', 'Nur eigene Nachrichten lassen sich löschen.');
  END IF;
  RETURN jsonb_build_object('ok', true);
END $$;

DO $$
DECLARE f text;
BEGIN
  FOREACH f IN ARRAY ARRAY[
    'private_rooms_tidy()',
    'private_room_person_ok(uuid)',
    'private_room_view(uuid, uuid)',
    'private_room_list(uuid)',
    'private_room_create(uuid, text, text, uuid[])',
    'private_room_invite(uuid, uuid, uuid[])',
    'private_room_leave(uuid, uuid)',
    'private_room_remove(uuid, uuid, uuid)',
    'private_room_invitations(uuid)',
    'private_room_respond(uuid, uuid, boolean)',
    'private_room_message_json(uuid)',
    'private_room_messages_of(uuid, uuid, integer)',
    'private_room_send(uuid, uuid, text, text, text, uuid)',
    'private_room_delete_message(uuid, uuid)'
  ] LOOP
    EXECUTE format('REVOKE ALL ON FUNCTION public.%s FROM PUBLIC, anon, authenticated', f);
    EXECUTE format('GRANT EXECUTE ON FUNCTION public.%s TO service_role', f);
  END LOOP;
END $$;
