-- v214: Rights in private rooms.
-- Order: main admin (root_admin) > owner > moderator > member.
--  * The owner has full rights in the own room only: delete the room,
--    remove people and messages, name moderators.
--  * Moderators count only for this room and only while it is active. A room
--    is active when somebody wrote or was live in it during the last 6 hours
--    (as long as messages live). After that the moderators are cleared.
--  * The main admin may open and manage every room, also against the owner.
--    Opening a room without being a member is written to admin_audit_log.
-- Ids: p_me is the profile id. Rows stored under the sign-in id of a bound
-- profile (profiles.auth_uid) are moved by private_room_adopt.
-- Idempotent.

ALTER TABLE public.private_rooms
  ADD COLUMN IF NOT EXISTS last_active_at timestamptz NOT NULL DEFAULT now(),
  ADD COLUMN IF NOT EXISTS last_live_at timestamptz;
ALTER TABLE public.private_room_members
  ADD COLUMN IF NOT EXISTS moderator_since timestamptz;

CREATE OR REPLACE FUNCTION public.private_room_active(p_room uuid) RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT COALESCE((SELECT r.last_active_at > now() - interval '6 hours'
                     FROM private_rooms r WHERE r.id = p_room), false)
$$;

-- 'root', 'owner', 'moderator', 'member' or NULL.
CREATE OR REPLACE FUNCTION public.private_room_level(p_me uuid, p_room uuid) RETURNS text
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT CASE
    WHEN NOT EXISTS (SELECT 1 FROM private_rooms r WHERE r.id = p_room) THEN NULL
    WHEN EXISTS (SELECT 1 FROM profiles p WHERE p.id = p_me AND p.role = 'root_admin') THEN 'root'
    ELSE (SELECT CASE WHEN m.role = 'owner' THEN 'owner'
                      WHEN m.moderator_since IS NOT NULL AND private_room_active(p_room) THEN 'moderator'
                      ELSE 'member' END
            FROM private_room_members m
           WHERE m.room_id = p_room AND m.profile_id = p_me AND m.status = 'accepted')
  END
$$;

CREATE OR REPLACE FUNCTION public.private_room_rank(p_me uuid, p_room uuid) RETURNS integer
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT CASE private_room_level(p_me, p_room)
    WHEN 'root' THEN 4 WHEN 'owner' THEN 3 WHEN 'moderator' THEN 2 WHEN 'member' THEN 1 ELSE 0 END
$$;

-- Reading with the own sign-in (live updates): members and the main admin,
-- also when the profile is bound by auth_uid.
CREATE OR REPLACE FUNCTION public.private_room_may_read(p_room uuid) RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT auth.uid() IS NOT NULL AND EXISTS (
    SELECT 1 FROM profiles p
     WHERE (p.id = auth.uid() OR p.auth_uid = auth.uid())
       AND private_room_level(p.id, p_room) IS NOT NULL)
$$;
REVOKE ALL ON FUNCTION public.private_room_may_read(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.private_room_may_read(uuid) TO authenticated, service_role;

DROP POLICY IF EXISTS private_rooms_member_read ON public.private_rooms;
CREATE POLICY private_rooms_member_read ON public.private_rooms
  FOR SELECT TO authenticated USING (public.private_room_may_read(id));
DROP POLICY IF EXISTS private_room_members_member_read ON public.private_room_members;
CREATE POLICY private_room_members_member_read ON public.private_room_members
  FOR SELECT TO authenticated USING (public.private_room_may_read(room_id));
DROP POLICY IF EXISTS private_room_messages_member_read ON public.private_room_messages;
CREATE POLICY private_room_messages_member_read ON public.private_room_messages
  FOR SELECT TO authenticated USING (public.private_room_may_read(room_id));

-- Messages older than 6 hours go, rooms without members go, and moderators
-- of quiet rooms lose their task.
CREATE OR REPLACE FUNCTION public.private_rooms_tidy() RETURNS void
LANGUAGE sql SECURITY DEFINER SET search_path = public AS $$
  DELETE FROM private_room_messages WHERE created_at < now() - interval '6 hours';
  DELETE FROM private_rooms r
   WHERE NOT EXISTS (SELECT 1 FROM private_room_members m
                      WHERE m.room_id = r.id AND m.status = 'accepted');
  UPDATE private_room_members m SET moderator_since = NULL
   WHERE m.moderator_since IS NOT NULL AND NOT private_room_active(m.room_id);
$$;

-- Somebody wrote or went live. Clears old moderators first, so they do not
-- come back when a quiet room wakes up.
CREATE OR REPLACE FUNCTION public.private_room_touch(p_room uuid) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  IF NOT private_room_active(p_room) THEN
    UPDATE private_room_members SET moderator_since = NULL
     WHERE room_id = p_room AND moderator_since IS NOT NULL;
  END IF;
  UPDATE private_rooms SET last_active_at = now() WHERE id = p_room;
END $$;

-- After somebody left or was removed: the longest member takes over when
-- there is no owner, an empty room goes.
CREATE OR REPLACE FUNCTION public.private_room_after_exit(p_room uuid) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM private_room_members
                  WHERE room_id = p_room AND role = 'owner' AND status = 'accepted') THEN
    UPDATE private_room_members SET role = 'owner', moderator_since = NULL
     WHERE (room_id, profile_id) = (
       SELECT room_id, profile_id FROM private_room_members
        WHERE room_id = p_room AND status = 'accepted' ORDER BY joined_at LIMIT 1);
  END IF;
  DELETE FROM private_rooms r WHERE r.id = p_room
    AND NOT EXISTS (SELECT 1 FROM private_room_members m
                     WHERE m.room_id = r.id AND m.status = 'accepted');
END $$;

-- Moves rooms stored under the sign-in id to the bound profile.
CREATE OR REPLACE FUNCTION public.private_room_adopt(p_uid uuid, p_profile uuid) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  IF p_uid = p_profile OR NOT EXISTS (
      SELECT 1 FROM profiles p WHERE p.id = p_profile AND p.auth_uid = p_uid) THEN
    RETURN;
  END IF;
  INSERT INTO private_room_members AS t
         (room_id, profile_id, role, status, added_by, joined_at, last_read_at, moderator_since)
    SELECT room_id, p_profile, role, status, added_by, joined_at, last_read_at, moderator_since
      FROM private_room_members WHERE profile_id = p_uid
    ON CONFLICT (room_id, profile_id) DO UPDATE SET
      role = CASE WHEN excluded.role = 'owner' THEN 'owner' ELSE t.role END,
      status = CASE WHEN excluded.status = 'accepted' THEN 'accepted' ELSE t.status END,
      moderator_since = COALESCE(t.moderator_since, excluded.moderator_since);
  DELETE FROM private_room_members WHERE profile_id = p_uid;
  UPDATE private_room_messages SET profile_id = p_profile WHERE profile_id = p_uid;
  UPDATE private_rooms SET created_by = p_profile WHERE created_by = p_uid;
END $$;

-- The main admin opened a room without being a member (once per hour).
CREATE OR REPLACE FUNCTION public.private_room_log_visit(p_me uuid, p_room uuid, p_action text) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  IF private_room_level(p_me, p_room) IS DISTINCT FROM 'root'
     OR private_room_is_member(p_room, p_me)
     OR EXISTS (SELECT 1 FROM admin_audit_log a
                 WHERE a.action = p_action AND a.room_name = 'private:' || p_room
                   AND a.created_at > now() - interval '1 hour') THEN
    RETURN;
  END IF;
  INSERT INTO admin_audit_log (admin_username, action, room_name, world, details)
    SELECT COALESCE(NULLIF((SELECT username FROM profiles WHERE id = p_me), ''), 'Haupt-Admin'),
           p_action, 'private:' || r.id, r.world, jsonb_build_object('by', p_me)
      FROM private_rooms r WHERE r.id = p_room;
END $$;

CREATE OR REPLACE FUNCTION public.private_room_view(p_me uuid, p_room uuid) RETURNS jsonb
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT jsonb_build_object(
    'id', r.id, 'name', r.name, 'world', r.world, 'created_at', r.created_at,
    'active', private_room_active(r.id),
    'my_level', private_room_level(p_me, r.id),
    'is_member', private_room_is_member(r.id, p_me),
    'my_role', (SELECT m.role FROM private_room_members m WHERE m.room_id = r.id AND m.profile_id = p_me),
    'members', COALESCE((
      SELECT jsonb_agg(jsonb_build_object(
               'id', m.profile_id, 'role', m.role, 'status', m.status,
               'level', private_room_level(m.profile_id, r.id),
               'moderator', m.moderator_since IS NOT NULL AND private_room_active(r.id),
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
  WHERE r.id = p_room AND private_room_level(p_me, r.id) IS NOT NULL
$$;

-- All rooms the main admin is not in. Without message text: reading starts
-- with opening the room, and that is logged.
CREATE OR REPLACE FUNCTION public.private_room_all(p_me uuid) RETURNS jsonb
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT COALESCE(jsonb_agg((private_room_view(p_me, r.id) - 'last') ORDER BY r.last_active_at DESC), '[]'::jsonb)
    FROM private_rooms r
   WHERE EXISTS (SELECT 1 FROM profiles p WHERE p.id = p_me AND p.role = 'root_admin')
     AND NOT private_room_is_member(r.id, p_me)
$$;

CREATE OR REPLACE FUNCTION public.private_room_invite(p_me uuid, p_room uuid, p_members uuid[])
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_new uuid[];
  v_count integer;
BEGIN
  IF private_room_rank(p_me, p_room) < 3 THEN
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
BEGIN
  DELETE FROM private_room_members WHERE room_id = p_room AND profile_id = p_me;
  IF FOUND THEN PERFORM private_room_after_exit(p_room); END IF;
  RETURN jsonb_build_object('ok', true);
END $$;

-- Take a person out: only with a higher rank than the person has.
CREATE OR REPLACE FUNCTION public.private_room_remove(p_me uuid, p_room uuid, p_member uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  IF private_room_rank(p_me, p_room) < 2 THEN
    RETURN jsonb_build_object('error', 'Das dürfen nur der Ersteller und die Moderatoren des Raums.');
  END IF;
  IF p_member = p_me THEN
    RETURN jsonb_build_object('error', 'Verlasse den Raum stattdessen.');
  END IF;
  IF private_room_rank(p_member, p_room) >= private_room_rank(p_me, p_room) THEN
    RETURN jsonb_build_object('error', 'Diese Person kannst du nicht entfernen.');
  END IF;
  DELETE FROM private_room_members WHERE room_id = p_room AND profile_id = p_member;
  PERFORM private_room_after_exit(p_room);
  RETURN jsonb_build_object('room', private_room_view(p_me, p_room));
END $$;

-- Delete the whole room with its messages: owner or main admin.
CREATE OR REPLACE FUNCTION public.private_room_delete(p_me uuid, p_room uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_rank integer := private_room_rank(p_me, p_room);
BEGIN
  IF v_rank = 0 THEN
    RETURN jsonb_build_object('error', 'Diesen Raum gibt es nicht mehr.');
  END IF;
  IF v_rank < 3 THEN
    RETURN jsonb_build_object('error', 'Löschen kann nur, wer den Raum angelegt hat.');
  END IF;
  PERFORM private_room_log_visit(p_me, p_room, 'private_room_delete');
  DELETE FROM private_rooms WHERE id = p_room;
  RETURN jsonb_build_object('ok', true);
END $$;

-- Name or dismiss a moderator: owner or main admin, only in an active room.
CREATE OR REPLACE FUNCTION public.private_room_set_moderator(p_me uuid, p_room uuid, p_member uuid, p_on boolean)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  IF private_room_rank(p_me, p_room) < 3 THEN
    RETURN jsonb_build_object('error', 'Moderatoren ernennt nur, wer den Raum angelegt hat.');
  END IF;
  IF COALESCE(p_on, false) THEN
    IF NOT private_room_active(p_room) THEN
      RETURN jsonb_build_object('error',
        'Der Raum ruht gerade. Schreibe etwas oder starte den Livestream, dann kannst du Moderatoren ernennen.');
    END IF;
    UPDATE private_room_members SET moderator_since = COALESCE(moderator_since, now())
     WHERE room_id = p_room AND profile_id = p_member AND status = 'accepted' AND role <> 'owner';
    IF NOT FOUND THEN
      RETURN jsonb_build_object('error', 'Diese Person ist noch nicht im Raum.');
    END IF;
  ELSE
    UPDATE private_room_members SET moderator_since = NULL
     WHERE room_id = p_room AND profile_id = p_member;
  END IF;
  RETURN jsonb_build_object('room', private_room_view(p_me, p_room),
                            'level', private_room_level(p_member, p_room));
END $$;

CREATE OR REPLACE FUNCTION public.private_room_messages_of(p_me uuid, p_room uuid, p_limit integer)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  IF private_room_level(p_me, p_room) IS NULL THEN
    RETURN jsonb_build_object('error', 'Diesen Raum gibt es nicht mehr.');
  END IF;
  PERFORM private_room_log_visit(p_me, p_room, 'private_room_open');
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
  IF private_room_level(p_me, p_room) IS NULL THEN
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
  PERFORM private_room_touch(p_room);
  INSERT INTO private_room_messages (room_id, profile_id, content, message_type, media_url,
                                     reply_to_id, reply_to_content, reply_to_sender_name)
    VALUES (p_room, p_me, v_text, v_type, CASE WHEN v_type = 'text' THEN NULL ELSE p_media_url END,
            v_reply.id, left(v_reply.content, 280), left(v_reply_name, 60))
    RETURNING id INTO v_id;
  UPDATE private_room_members SET last_read_at = now() WHERE room_id = p_room AND profile_id = p_me;
  RETURN jsonb_build_object('message', private_room_message_json(v_id));
END $$;

-- Own messages, or messages of somebody with a lower rank in this room.
CREATE OR REPLACE FUNCTION public.private_room_delete_message(p_me uuid, p_message uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v private_room_messages%ROWTYPE;
  v_rank integer;
BEGIN
  SELECT * INTO v FROM private_room_messages WHERE id = p_message;
  IF NOT FOUND THEN RETURN jsonb_build_object('ok', true); END IF;
  v_rank := private_room_rank(p_me, v.room_id);
  IF v.profile_id IS DISTINCT FROM p_me
     AND (v_rank < 2 OR v_rank <= private_room_rank(v.profile_id, v.room_id)) THEN
    RETURN jsonb_build_object('error', 'Diese Nachricht kannst du nicht löschen.');
  END IF;
  DELETE FROM private_room_messages WHERE id = p_message;
  RETURN jsonb_build_object('ok', true);
END $$;

-- Joining the livestream of a room. started = nobody was live in the last
-- 20 minutes (the app renews its pass every few minutes while it stays).
CREATE OR REPLACE FUNCTION public.private_room_live_enter(p_me uuid, p_room uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_level text := private_room_level(p_me, p_room);
  v_started boolean;
BEGIN
  IF v_level IS NULL THEN
    RETURN jsonb_build_object('error', 'In diesen Livestream dürfen nur Mitglieder des Raums.');
  END IF;
  IF v_level <> 'root' AND public.member_blocked(p_me, true) THEN
    RETURN jsonb_build_object('error', 'Du kannst gerade nicht am Livestream teilnehmen.');
  END IF;
  PERFORM private_room_log_visit(p_me, p_room, 'private_room_live');
  PERFORM private_room_touch(p_room);
  SELECT last_live_at IS NULL OR last_live_at < now() - interval '20 minutes'
    INTO v_started FROM private_rooms WHERE id = p_room FOR UPDATE;
  UPDATE private_rooms SET last_live_at = now() WHERE id = p_room;
  RETURN (SELECT jsonb_build_object(
            'level', private_room_level(p_me, p_room), 'started', v_started,
            'name', r.name, 'world', r.world,
            'others', COALESCE((SELECT jsonb_agg(m.profile_id) FROM private_room_members m
                                 WHERE m.room_id = r.id AND m.status = 'accepted'
                                   AND m.profile_id <> p_me), '[]'::jsonb))
            FROM private_rooms r WHERE r.id = p_room);
END $$;

DO $$
DECLARE f text;
BEGIN
  FOREACH f IN ARRAY ARRAY[
    'private_room_active(uuid)',
    'private_room_level(uuid, uuid)',
    'private_room_rank(uuid, uuid)',
    'private_rooms_tidy()',
    'private_room_touch(uuid)',
    'private_room_after_exit(uuid)',
    'private_room_adopt(uuid, uuid)',
    'private_room_log_visit(uuid, uuid, text)',
    'private_room_view(uuid, uuid)',
    'private_room_all(uuid)',
    'private_room_invite(uuid, uuid, uuid[])',
    'private_room_leave(uuid, uuid)',
    'private_room_remove(uuid, uuid, uuid)',
    'private_room_delete(uuid, uuid)',
    'private_room_set_moderator(uuid, uuid, uuid, boolean)',
    'private_room_messages_of(uuid, uuid, integer)',
    'private_room_send(uuid, uuid, text, text, text, uuid)',
    'private_room_delete_message(uuid, uuid)',
    'private_room_live_enter(uuid, uuid)'
  ] LOOP
    EXECUTE format('REVOKE ALL ON FUNCTION public.%s FROM PUBLIC, anon, authenticated', f);
    EXECUTE format('GRANT EXECUTE ON FUNCTION public.%s TO service_role', f);
  END LOOP;
END $$;
