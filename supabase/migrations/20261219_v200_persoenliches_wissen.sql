-- v200: Weltenbibliothek 7.0, knowledge part B (points 40 and 41).
-- Idempotent.
--
-- 1. research_watches gets the kind 'bibliothek': follow a topic in the
--    library's own content (worker cron, workers/src/cron/watch.js). Rows,
--    policies and the limit of 20 per member stay as in v154.
-- 2. Forschungsraeume: a workspace for one topic with notes, links and
--    sources. Private for its owner until the owner invites someone; an
--    invited member sees only the title and the inviting name until they
--    accept (consent). Members read and add; authors and the owner delete.
--    Only the owner invites, at most 12 people per room, 20 rooms per owner.

-- ── 1. Watch kind 'bibliothek' ───────────────────────────────────────────
ALTER TABLE public.research_watches DROP CONSTRAINT IF EXISTS research_watches_kind_check;
ALTER TABLE public.research_watches ADD CONSTRAINT research_watches_kind_check
  CHECK (kind IN ('thema', 'person', 'bibliothek'));

-- ── 2. Research rooms ────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.research_rooms (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  owner_id uuid NOT NULL DEFAULT auth.uid() REFERENCES auth.users(id) ON DELETE CASCADE,
  title text NOT NULL CHECK (char_length(btrim(title)) BETWEEN 3 AND 80),
  topic text NOT NULL DEFAULT '' CHECK (char_length(topic) <= 300),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS research_rooms_owner_idx ON public.research_rooms (owner_id);

CREATE TABLE IF NOT EXISTS public.research_room_members (
  room_id uuid NOT NULL REFERENCES public.research_rooms(id) ON DELETE CASCADE,
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  role text NOT NULL DEFAULT 'member' CHECK (role IN ('owner', 'member')),
  state text NOT NULL DEFAULT 'invited' CHECK (state IN ('invited', 'accepted')),
  invited_by uuid REFERENCES auth.users(id) ON DELETE SET NULL,
  invited_at timestamptz NOT NULL DEFAULT now(),
  joined_at timestamptz,
  PRIMARY KEY (room_id, user_id)
);
CREATE INDEX IF NOT EXISTS research_room_members_user_idx ON public.research_room_members (user_id);

CREATE TABLE IF NOT EXISTS public.research_room_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  room_id uuid NOT NULL REFERENCES public.research_rooms(id) ON DELETE CASCADE,
  author_id uuid NOT NULL DEFAULT auth.uid() REFERENCES auth.users(id) ON DELETE CASCADE,
  kind text NOT NULL CHECK (kind IN ('notiz', 'link', 'quelle')),
  text text NOT NULL DEFAULT '' CHECK (char_length(text) <= 4000),
  url text CHECK (url IS NULL OR (url ~* '^https?://' AND char_length(url) <= 1000)),
  created_at timestamptz NOT NULL DEFAULT now(),
  CHECK (char_length(btrim(text)) > 0 OR url IS NOT NULL)
);
CREATE INDEX IF NOT EXISTS research_room_items_room_idx ON public.research_room_items (room_id, created_at DESC);

ALTER TABLE public.research_rooms ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.research_room_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.research_room_items ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.research_rooms FROM anon, authenticated;
REVOKE ALL ON public.research_room_members FROM anon, authenticated;
REVOKE ALL ON public.research_room_items FROM anon, authenticated;
GRANT SELECT, INSERT (title, topic), UPDATE (title, topic), DELETE ON public.research_rooms TO authenticated;
GRANT SELECT, DELETE ON public.research_room_members TO authenticated;
GRANT SELECT, INSERT (room_id, kind, text, url), DELETE ON public.research_room_items TO authenticated;
GRANT ALL ON public.research_rooms, public.research_room_members, public.research_room_items TO service_role;

-- Membership checks without recursive policies.
CREATE OR REPLACE FUNCTION public.research_room_state(p_room uuid) RETURNS text
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT m.state FROM public.research_room_members m
   WHERE m.room_id = p_room AND m.user_id = auth.uid()
$$;
CREATE OR REPLACE FUNCTION public.research_room_is_owner(p_room uuid) RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT EXISTS (SELECT 1 FROM public.research_rooms r WHERE r.id = p_room AND r.owner_id = auth.uid())
$$;
REVOKE ALL ON FUNCTION public.research_room_state(uuid) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.research_room_is_owner(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.research_room_state(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.research_room_is_owner(uuid) TO authenticated;

DROP POLICY IF EXISTS research_rooms_read ON public.research_rooms;
CREATE POLICY research_rooms_read ON public.research_rooms FOR SELECT TO authenticated
  USING (owner_id = (SELECT auth.uid()) OR public.research_room_state(id) IS NOT NULL);
DROP POLICY IF EXISTS research_rooms_add ON public.research_rooms;
CREATE POLICY research_rooms_add ON public.research_rooms FOR INSERT TO authenticated
  WITH CHECK (owner_id = (SELECT auth.uid()));
DROP POLICY IF EXISTS research_rooms_edit ON public.research_rooms;
CREATE POLICY research_rooms_edit ON public.research_rooms FOR UPDATE TO authenticated
  USING (owner_id = (SELECT auth.uid())) WITH CHECK (owner_id = (SELECT auth.uid()));
DROP POLICY IF EXISTS research_rooms_remove ON public.research_rooms;
CREATE POLICY research_rooms_remove ON public.research_rooms FOR DELETE TO authenticated
  USING (owner_id = (SELECT auth.uid()));

DROP POLICY IF EXISTS research_room_members_read ON public.research_room_members;
CREATE POLICY research_room_members_read ON public.research_room_members FOR SELECT TO authenticated
  USING (user_id = (SELECT auth.uid()) OR public.research_room_state(room_id) = 'accepted');
-- Leave or decline (never the owner row), or the owner removes someone.
DROP POLICY IF EXISTS research_room_members_remove ON public.research_room_members;
CREATE POLICY research_room_members_remove ON public.research_room_members FOR DELETE TO authenticated
  USING (role <> 'owner' AND (user_id = (SELECT auth.uid()) OR public.research_room_is_owner(room_id)));

DROP POLICY IF EXISTS research_room_items_read ON public.research_room_items;
CREATE POLICY research_room_items_read ON public.research_room_items FOR SELECT TO authenticated
  USING (public.research_room_state(room_id) = 'accepted');
DROP POLICY IF EXISTS research_room_items_add ON public.research_room_items;
CREATE POLICY research_room_items_add ON public.research_room_items FOR INSERT TO authenticated
  WITH CHECK (author_id = (SELECT auth.uid()) AND public.research_room_state(room_id) = 'accepted');
DROP POLICY IF EXISTS research_room_items_remove ON public.research_room_items;
CREATE POLICY research_room_items_remove ON public.research_room_items FOR DELETE TO authenticated
  USING (author_id = (SELECT auth.uid()) OR public.research_room_is_owner(room_id));

-- New room: limit per owner, the owner becomes its first member.
CREATE OR REPLACE FUNCTION public.research_room_before_insert() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
BEGIN
  IF auth.uid() IS NOT NULL AND
     (SELECT count(*) FROM public.research_rooms r WHERE r.owner_id = auth.uid()) >= 20 THEN
    RAISE EXCEPTION 'too many rooms' USING ERRCODE = '54000';
  END IF;
  NEW.title := btrim(NEW.title);
  NEW.topic := btrim(COALESCE(NEW.topic, ''));
  RETURN NEW;
END $$;
CREATE OR REPLACE FUNCTION public.research_room_after_insert() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
BEGIN
  INSERT INTO public.research_room_members (room_id, user_id, role, state, joined_at)
    VALUES (NEW.id, NEW.owner_id, 'owner', 'accepted', now())
    ON CONFLICT DO NOTHING;
  RETURN NEW;
END $$;
REVOKE ALL ON FUNCTION public.research_room_before_insert() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.research_room_after_insert() FROM PUBLIC, anon, authenticated;
DROP TRIGGER IF EXISTS research_rooms_before ON public.research_rooms;
CREATE TRIGGER research_rooms_before BEFORE INSERT ON public.research_rooms
  FOR EACH ROW EXECUTE FUNCTION public.research_room_before_insert();
DROP TRIGGER IF EXISTS research_rooms_after ON public.research_rooms;
CREATE TRIGGER research_rooms_after AFTER INSERT ON public.research_rooms
  FOR EACH ROW EXECUTE FUNCTION public.research_room_after_insert();

-- At most 500 entries per room.
CREATE OR REPLACE FUNCTION public.research_room_item_limit() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
BEGIN
  IF (SELECT count(*) FROM public.research_room_items i WHERE i.room_id = NEW.room_id) >= 500 THEN
    RAISE EXCEPTION 'room full' USING ERRCODE = '54000';
  END IF;
  NEW.text := btrim(NEW.text);
  RETURN NEW;
END $$;
REVOKE ALL ON FUNCTION public.research_room_item_limit() FROM PUBLIC, anon, authenticated;
DROP TRIGGER IF EXISTS research_room_items_limit ON public.research_room_items;
CREATE TRIGGER research_room_items_limit BEFORE INSERT ON public.research_room_items
  FOR EACH ROW EXECUTE FUNCTION public.research_room_item_limit();

-- My rooms and invitations, with names and counts.
CREATE OR REPLACE FUNCTION public.my_research_rooms()
RETURNS TABLE (id uuid, title text, topic text, owner_name text, is_owner boolean,
               state text, members integer, items integer, updated_at timestamptz)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT r.id, r.title,
         CASE WHEN m.state = 'accepted' THEN r.topic ELSE '' END,
         COALESCE(NULLIF(p.username, ''), 'Mitglied'),
         r.owner_id = auth.uid(), m.state,
         (SELECT count(*)::int FROM public.research_room_members x WHERE x.room_id = r.id AND x.state = 'accepted'),
         CASE WHEN m.state = 'accepted'
              THEN (SELECT count(*)::int FROM public.research_room_items i WHERE i.room_id = r.id) ELSE 0 END,
         GREATEST(r.updated_at, COALESCE((SELECT max(i.created_at) FROM public.research_room_items i
                                           WHERE i.room_id = r.id AND m.state = 'accepted'), r.updated_at))
    FROM public.research_room_members m
    JOIN public.research_rooms r ON r.id = m.room_id
    LEFT JOIN public.profiles p ON p.id = r.owner_id
   WHERE m.user_id = auth.uid()
   ORDER BY (m.state = 'invited') DESC, 9 DESC
$$;

-- People of a room, for its accepted members.
CREATE OR REPLACE FUNCTION public.research_room_people(p_room uuid)
RETURNS TABLE (user_id uuid, name text, role text, state text)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT m.user_id, COALESCE(NULLIF(p.username, ''), 'Mitglied'), m.role, m.state
    FROM public.research_room_members m
    LEFT JOIN public.profiles p ON p.id = m.user_id
   WHERE m.room_id = p_room AND public.research_room_state(p_room) = 'accepted'
   ORDER BY (m.role = 'owner') DESC, m.invited_at
$$;

-- Author names of the entries, for accepted members.
CREATE OR REPLACE FUNCTION public.research_room_entries(p_room uuid)
RETURNS TABLE (id uuid, kind text, text text, url text, author_id uuid, author_name text, created_at timestamptz)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT i.id, i.kind, i.text, i.url, i.author_id, COALESCE(NULLIF(p.username, ''), 'Mitglied'), i.created_at
    FROM public.research_room_items i
    LEFT JOIN public.profiles p ON p.id = i.author_id
   WHERE i.room_id = p_room AND public.research_room_state(p_room) = 'accepted'
   ORDER BY i.created_at DESC
   LIMIT 500
$$;

-- The owner invites someone by user name. The invited person gets a push
-- and decides; nothing of the room is visible to them before they accept.
CREATE OR REPLACE FUNCTION public.research_room_invite(p_room uuid, p_name text)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  v_me uuid := auth.uid();
  v_target uuid;
  v_title text;
  v_my_name text;
BEGIN
  IF v_me IS NULL THEN
    RETURN jsonb_build_object('error', 'Bitte melde dich zuerst an.');
  END IF;
  SELECT r.title INTO v_title FROM public.research_rooms r WHERE r.id = p_room AND r.owner_id = v_me;
  IF v_title IS NULL THEN
    RETURN jsonb_build_object('error', 'Nur wer den Raum angelegt hat, kann einladen.');
  END IF;
  SELECT p.id INTO v_target FROM public.profiles p
   WHERE lower(p.username) = lower(btrim(COALESCE(p_name, '')))
     AND NOT COALESCE(p.is_banned, false)
   LIMIT 1;
  IF v_target IS NULL THEN
    RETURN jsonb_build_object('error', 'Diesen Namen gibt es nicht.');
  END IF;
  IF v_target = v_me THEN
    RETURN jsonb_build_object('error', 'Du bist schon im Raum.');
  END IF;
  IF EXISTS (SELECT 1 FROM public.research_room_members m WHERE m.room_id = p_room AND m.user_id = v_target) THEN
    RETURN jsonb_build_object('error', 'Diese Person ist schon eingeladen oder dabei.');
  END IF;
  IF (SELECT count(*) FROM public.research_room_members m WHERE m.room_id = p_room) >= 12 THEN
    RETURN jsonb_build_object('error', 'Höchstens 12 Personen in einem Raum.');
  END IF;
  INSERT INTO public.research_room_members (room_id, user_id, role, state, invited_by)
    VALUES (p_room, v_target, 'member', 'invited', v_me);
  SELECT COALESCE(NULLIF(p.username, ''), 'Jemand') INTO v_my_name FROM public.profiles p WHERE p.id = v_me;
  BEGIN
    INSERT INTO public.notification_queue (user_id, title, body, data)
      VALUES (v_target, 'Einladung in einen Forschungsraum',
              COALESCE(v_my_name, 'Jemand') || ' lädt dich in „' || v_title || '“ ein. Du entscheidest, ob du mitmachst.',
              jsonb_build_object('type', 'research_room', 'research_room', p_room));
  EXCEPTION WHEN others THEN
    NULL; -- The invitation also shows in the app without a push.
  END;
  RETURN jsonb_build_object('ok', true);
END $$;

-- The invited person answers: join or decline.
CREATE OR REPLACE FUNCTION public.research_room_answer(p_room uuid, p_accept boolean)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM public.research_room_members m
                  WHERE m.room_id = p_room AND m.user_id = auth.uid() AND m.state = 'invited') THEN
    RETURN jsonb_build_object('error', 'Diese Einladung gibt es nicht mehr.');
  END IF;
  IF p_accept THEN
    UPDATE public.research_room_members SET state = 'accepted', joined_at = now()
     WHERE room_id = p_room AND user_id = auth.uid();
  ELSE
    DELETE FROM public.research_room_members WHERE room_id = p_room AND user_id = auth.uid();
  END IF;
  RETURN jsonb_build_object('ok', true);
END $$;

REVOKE ALL ON FUNCTION public.my_research_rooms() FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.research_room_people(uuid) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.research_room_entries(uuid) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.research_room_invite(uuid, text) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.research_room_answer(uuid, boolean) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.my_research_rooms() TO authenticated;
GRANT EXECUTE ON FUNCTION public.research_room_people(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.research_room_entries(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.research_room_invite(uuid, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.research_room_answer(uuid, boolean) TO authenticated;
