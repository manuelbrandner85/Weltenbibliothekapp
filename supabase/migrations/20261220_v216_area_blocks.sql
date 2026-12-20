-- Areas closed by the admin also count for everything the app writes
-- directly into the database (posts, comments, places, points, chat).
CREATE OR REPLACE FUNCTION public.area_blocked(p_ids text[], p_names text[], p_scope text)
RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT EXISTS (
      SELECT 1 FROM public.user_restrictions r
      WHERE r.scope IN ('all', p_scope)
        AND (r.is_permanent OR r.expires_at IS NULL OR r.expires_at > now())
        AND (r.user_id = ANY (p_ids) OR r.username = ANY (p_names)))
    OR EXISTS (
      SELECT 1 FROM public.profiles p
      WHERE p.id::text = ANY (p_ids) AND p.is_banned IS TRUE)
$$;
REVOKE ALL ON FUNCTION public.area_blocked(text[], text[], text) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.area_blocked(text[], text[], text) TO service_role;

-- Trigger argument: the area of the table. Points are skipped quietly,
-- everything else is refused with a message the app can show.
CREATE OR REPLACE FUNCTION public.keep_area_closed() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  me uuid := auth.uid();
  ids text[];
  names text[];
BEGIN
  IF me IS NULL THEN RETURN NEW; END IF;  -- server, which checks itself
  SELECT array_agg(p.id::text), array_agg(p.username) FILTER (WHERE p.username <> '')
    INTO ids, names
    FROM public.profiles p WHERE p.id = me OR p.auth_uid = me;
  ids := COALESCE(ids, '{}') || me::text;
  names := array_remove(COALESCE(names, '{}') || (to_jsonb(NEW) ->> 'username'), NULL);
  IF public.area_blocked(ids, names, TG_ARGV[0]) THEN
    IF TG_ARGV[0] = 'earn_xp' THEN RETURN NULL; END IF;
    RAISE EXCEPTION 'Dieser Bereich ist gerade für dich gesperrt.' USING ERRCODE = '42501';
  END IF;
  RETURN NEW;
END $$;
REVOKE ALL ON FUNCTION public.keep_area_closed() FROM PUBLIC, anon, authenticated;

DO $$
DECLARE t text[];
BEGIN
  FOREACH t SLICE 1 IN ARRAY ARRAY[
    ['chat_messages', 'chat'], ['message_reactions', 'chat'],
    ['community_posts', 'create_articles'], ['articles', 'create_articles'],
    ['unseen_stories', 'create_articles'],
    ['community_post_comments', 'comment'], ['comments', 'comment'],
    ['thread_annotations', 'comment'],
    ['user_research_pins', 'create_pins'], ['karten_vorschlaege', 'create_pins'],
    ['user_power_spots', 'create_pins'],
    ['live_schedules', 'livestream'], ['hand_raise_queue', 'livestream'],
    ['community_post_likes', 'all'], ['likes', 'all'], ['guild_members', 'all'],
    ['guilds', 'all'], ['research_rooms', 'all'], ['research_room_items', 'all'],
    ['point_events', 'earn_xp']
  ] LOOP
    IF to_regclass('public.' || t[1]) IS NOT NULL THEN
      EXECUTE format('DROP TRIGGER IF EXISTS aa_area_closed ON public.%I', t[1]);
      EXECUTE format('CREATE TRIGGER aa_area_closed BEFORE INSERT ON public.%I
        FOR EACH ROW EXECUTE FUNCTION public.keep_area_closed(%L)', t[1], t[2]);
    END IF;
  END LOOP;
END $$;
