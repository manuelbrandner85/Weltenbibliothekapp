-- v378: Two accounts of the same person become one.
--
-- merge_profiles() moves everything that belongs to the old account to the
-- new one and removes the old account. All in one transaction: either all of
-- it happens or nothing. With p_commit = false the same steps run and are
-- taken back, so the preview shows exactly what would happen.
-- Tables are found through the catalog, so new ones are covered as well.
-- Server key only. Idempotent.

-- ── 1. What was merged (for questions afterwards) ─────────────────────────
CREATE TABLE IF NOT EXISTS public.profile_merges (
  id          uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  old_id      uuid NOT NULL,
  new_id      uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  old_profile jsonb NOT NULL,
  moved       jsonb NOT NULL DEFAULT '{}'::jsonb,
  -- entries both accounts had: the one of the new account stayed
  dropped     jsonb NOT NULL DEFAULT '[]'::jsonb,
  merged_by   text NOT NULL DEFAULT '',
  reason      text NOT NULL DEFAULT '',
  created_at  timestamptz NOT NULL DEFAULT now()
);
ALTER TABLE public.profile_merges ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.profile_merges FROM PUBLIC, anon, authenticated;
GRANT ALL ON public.profile_merges TO service_role;

-- ── 2. Marks of the Tresor keep their owner, except while merging ─────────
CREATE OR REPLACE FUNCTION public.tresor_marks_stamp() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
BEGIN
  IF TG_OP = 'UPDATE' AND current_setting('wb.merging', true) = 'on' THEN RETURN NEW; END IF;
  IF TG_OP = 'INSERT' THEN
    NEW.user_id := public.my_profile_id();
    NEW.created_at := now();
  ELSE
    NEW.user_id := OLD.user_id;
    NEW.created_at := OLD.created_at;
  END IF;
  NEW.updated_at := now();
  RETURN NEW;
END $$;
REVOKE ALL ON FUNCTION public.tresor_marks_stamp() FROM PUBLIC, anon, authenticated;

-- ── 3. One entry that both accounts have ──────────────────────────────────
-- p_row (old account) collides with an entry of the new account on the
-- unique index p_index. The new one stays; progress takes the better of
-- both, a leading role is kept, and what hangs on the old entry moves over.
CREATE OR REPLACE FUNCTION public.merge_double_row(
  p_table regclass, p_row tid, p_col text, p_target text, p_index text
) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  keys text[];
  cond text;
  stay tid;
  a record;
  f record;
  sets text[] := '{}';
  progress boolean := p_table::text ~ '(_progress|user_skill_tree|user_stats|chat_read_receipts)$';
BEGIN
  SELECT array_agg(att.attname::text) INTO keys
    FROM pg_catalog.pg_index i
    JOIN pg_catalog.pg_class c ON c.oid = i.indexrelid
    CROSS JOIN LATERAL unnest(i.indkey::int2[]) k(n)
    JOIN pg_catalog.pg_attribute att ON att.attrelid = i.indrelid AND att.attnum = k.n
    WHERE i.indrelid = p_table AND c.relname = p_index;
  IF p_col = ANY (keys) THEN
    SELECT string_agg(CASE WHEN k = p_col THEN format('s.%I::text = %L', k, p_target)
                           ELSE format('s.%1$I = o.%1$I', k) END, ' AND ')
      INTO cond FROM unnest(keys) k;
    EXECUTE format('SELECT s.ctid FROM %1$s s, %1$s o WHERE o.ctid = $1 AND s.ctid <> $1 AND %2$s LIMIT 1',
      p_table, cond) INTO stay USING p_row;
  END IF;

  IF stay IS NOT NULL THEN
    FOR a IN SELECT attname::text AS n, format_type(atttypid, NULL) AS t FROM pg_catalog.pg_attribute
             WHERE attrelid = p_table AND attnum > 0 AND NOT attisdropped AND attgenerated = ''
               AND attname::text <> ALL (keys) AND attname NOT IN ('id', 'user_id', 'profile_id') LOOP
      IF a.n IN ('joined_at', 'completed_at', 'unlocked_at')
         OR (progress AND a.n = 'created_at') THEN
        sets := sets || format('%1$I = LEAST(s.%1$I, o.%1$I)', a.n);
      ELSIF a.n = 'cleared_at' THEN  -- an emptied chat stays empty
        sets := sets || format('%1$I = GREATEST(s.%1$I, o.%1$I)', a.n);
      ELSIF a.n = 'role' AND cardinality(keys) > 1 THEN
        sets := sets || format('%1$I = CASE WHEN o.%1$I IN (''leader'', ''owner'') THEN o.%1$I ELSE s.%1$I END', a.n);
      ELSIF progress AND a.t = 'boolean' THEN
        sets := sets || format('%1$I = COALESCE(s.%1$I, false) OR COALESCE(o.%1$I, false)', a.n);
      ELSIF progress AND (a.t IN ('integer', 'bigint', 'smallint', 'numeric', 'real', 'double precision')
                          OR a.t LIKE 'timestamp%') THEN
        sets := sets || format('%1$I = GREATEST(s.%1$I, o.%1$I)', a.n);
      ELSIF progress THEN
        sets := sets || format('%1$I = COALESCE(s.%1$I, o.%1$I)', a.n);
      END IF;
    END LOOP;

    -- What refers to the old entry now refers to the one that stays.
    FOR f IN
      SELECT c.conrelid::regclass AS child, ca.attname::text AS ccol, pa.attname::text AS pcol
      FROM pg_catalog.pg_constraint c
      JOIN pg_catalog.pg_attribute ca ON ca.attrelid = c.conrelid AND ca.attnum = c.conkey[1]
      JOIN pg_catalog.pg_attribute pa ON pa.attrelid = c.confrelid AND pa.attnum = c.confkey[1]
      WHERE c.contype = 'f' AND c.confrelid = p_table AND cardinality(c.conkey) = 1
        AND pa.attname::text <> p_col
    LOOP
      BEGIN
        EXECUTE format('UPDATE %1$s x SET %2$I = s.%3$I FROM %4$s s, %4$s o
                        WHERE s.ctid = $1 AND o.ctid = $2 AND x.%2$I = o.%3$I',
          f.child, f.ccol, f.pcol, p_table) USING stay, p_row;
      EXCEPTION WHEN unique_violation THEN NULL;  -- the new account has it too
      END;
    END LOOP;
    IF cardinality(sets) > 0 THEN
      EXECUTE format('UPDATE %1$s s SET %2$s FROM %1$s o WHERE s.ctid = $1 AND o.ctid = $2',
        p_table, array_to_string(sets, ', ')) USING stay, p_row;
    END IF;
  END IF;
  EXECUTE format('DELETE FROM %s WHERE ctid = $1', p_table) USING p_row;
END $$;
REVOKE ALL ON FUNCTION public.merge_double_row(regclass, tid, text, text, text) FROM PUBLIC, anon, authenticated;

-- ── 4. The merge ──────────────────────────────────────────────────────────
-- result: merged, preview, same, not_found, no_sign_in, team_account, blocked
CREATE OR REPLACE FUNCTION public.merge_profiles(
  p_old uuid, p_new uuid, p_by text DEFAULT '', p_reason text DEFAULT '', p_commit boolean DEFAULT false
) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' SET statement_timeout = '60s' AS $$
DECLARE
  o public.profiles%ROWTYPE;
  n public.profiles%ROWTYPE;
  new_auth uuid;
  old_ids text[];
  new_ids text[];
  gone uuid[];
  c record;
  r record;
  aim text;
  cnt integer;
  tries integer;
  why text;
  other uuid;
  chat uuid;
  twice integer := 0;
  more integer := 0;
  total integer;
  doubles integer := 0;
  moved jsonb := '{}'::jsonb;
  dropped jsonb := '[]'::jsonb;
  row_json jsonb;
  fill text;
  held boolean;
BEGIN
  IF session_user = 'authenticator' AND NOT public.caller_is_service() THEN
    RAISE EXCEPTION 'not allowed' USING ERRCODE = '42501';
  END IF;
  IF p_old IS NULL OR p_new IS NULL THEN RETURN jsonb_build_object('result', 'not_found'); END IF;
  IF p_old = p_new THEN RETURN jsonb_build_object('result', 'same'); END IF;
  -- Always in the same order, so two merges never wait for each other.
  PERFORM 1 FROM public.profiles WHERE id IN (p_old, p_new) ORDER BY id FOR UPDATE;
  SELECT * INTO o FROM public.profiles WHERE id = p_old;
  SELECT * INTO n FROM public.profiles WHERE id = p_new;
  IF o.id IS NULL OR n.id IS NULL THEN RETURN jsonb_build_object('result', 'not_found'); END IF;
  -- Rights are never handed over by a merge.
  IF public.role_rank(o.role) > 0 OR lower(trim(COALESCE(o.username, ''))) = 'weltenbibliothek' THEN
    RETURN jsonb_build_object('result', 'team_account');
  END IF;
  -- A block must not disappear with the old account.
  IF COALESCE(o.is_banned, false) OR COALESCE(n.is_banned, false)
     OR public.member_blocked(p_old, true) OR public.member_blocked(p_new, true) THEN
    RETURN jsonb_build_object('result', 'blocked');
  END IF;
  -- The same for every smaller measure: a single area, one live room, a mute.
  IF COALESCE((to_jsonb(o) ->> 'shadow_banned')::boolean, false) OR COALESCE((to_jsonb(n) ->> 'shadow_banned')::boolean, false)
     OR COALESCE((to_jsonb(o) ->> 'muted_until')::timestamptz > now(), false)
     OR COALESCE((to_jsonb(n) ->> 'muted_until')::timestamptz > now(), false) THEN
    RETURN jsonb_build_object('result', 'blocked');
  END IF;
  FOR c IN SELECT * FROM (VALUES
      ('user_restrictions', 'user_id', '(x.is_permanent OR x.expires_at IS NULL OR x.expires_at > now())'),
      ('admin_bans', 'user_id', '(x.is_permanent OR x.expires_at IS NULL OR x.expires_at > now())'),
      ('admin_mutes', 'user_id', '(x.expires_at IS NULL OR x.expires_at > now())'),
      ('live_room_bans', 'identity', 'x.until > now()'),
      ('live_room_mutes', 'identity', 'x.until > now()')) v(name, col, active) LOOP
    CONTINUE WHEN to_regclass('public.' || c.name) IS NULL;
    EXECUTE format('SELECT EXISTS (SELECT 1 FROM public.%I x WHERE (lower(x.%I::text) = ANY ($1)
        OR lower(to_jsonb(x) ->> ''username'') = ANY ($1)) AND %s)', c.name, c.col, c.active)
      INTO held USING ARRAY(SELECT lower(i) FROM unnest(ARRAY[o.id::text, o.auth_uid::text, o.legacy_user_id, o.username,
        n.id::text, n.auth_uid::text, n.legacy_user_id, n.username]) i WHERE COALESCE(i, '') <> '');
    IF held THEN RETURN jsonb_build_object('result', 'blocked'); END IF;
  END LOOP;

  new_auth := COALESCE(n.auth_uid, (SELECT u.id FROM auth.users u WHERE u.id = p_new));
  IF new_auth IS NULL THEN RETURN jsonb_build_object('result', 'no_sign_in'); END IF;
  new_ids := array_remove(ARRAY[p_new::text, n.auth_uid::text, n.legacy_user_id], NULL);
  SELECT array_agg(DISTINCT i) INTO old_ids
    FROM unnest(ARRAY[p_old::text, o.auth_uid::text, NULLIF(o.legacy_user_id, '')]) i
    WHERE i IS NOT NULL AND i <> ALL (new_ids);

  BEGIN  -- taken back as a whole for the preview
    SET CONSTRAINTS ALL IMMEDIATE;
    PERFORM set_config('wb.merging', 'on', true);

    -- Points: what both have counts once.
    SELECT COALESCE(sum(d.points), 0) INTO twice FROM public.point_events d
      WHERE d.profile_id = p_old
        AND EXISTS (SELECT 1 FROM public.point_events m WHERE m.profile_id = p_new AND m.key = d.key);
    IF to_regclass('public.module_xp_awards') IS NOT NULL THEN
      SELECT COALESCE(sum(d.xp), 0) INTO more FROM public.module_xp_awards d
        WHERE d.user_id = ANY (old_ids)
          AND EXISTS (SELECT 1 FROM public.module_xp_awards m
            WHERE m.user_id = ANY (new_ids) AND m.kind = d.kind AND m.module_code = d.module_code);
      twice := twice + more;
    END IF;
    INSERT INTO public.points_by_day AS b (profile_id, day, points)
      SELECT p_new, d.day, d.points FROM public.points_by_day d WHERE d.profile_id = p_old
      ON CONFLICT (profile_id, day) DO UPDATE SET points = b.points + EXCLUDED.points;
    DELETE FROM public.points_by_day WHERE profile_id = p_old;
    PERFORM set_config('wb.carried_over', 'on', true);  -- not points of today
    UPDATE public.profiles SET xp = COALESCE(xp, 0) + GREATEST(COALESCE(o.xp, 0) - twice, 0)
      WHERE id = p_new RETURNING xp INTO total;
    PERFORM set_config('wb.carried_over', 'off', true);

    -- Friendships keep their fixed order of the two ids.
    IF to_regclass('public.friendships') IS NOT NULL THEN
      cnt := 0;
      FOR r IN SELECT * FROM public.friendships f WHERE p_old IN (f.a, f.b) LOOP
        DELETE FROM public.friendships f WHERE f.a = r.a AND f.b = r.b;
        other := CASE WHEN r.a = p_old THEN r.b ELSE r.a END;
        CONTINUE WHEN other = p_new;
        INSERT INTO public.friendships AS f (a, b, asked_by, status, created_at, answered_at)
          VALUES (LEAST(p_new, other), GREATEST(p_new, other),
                  CASE WHEN r.asked_by = p_old THEN p_new ELSE r.asked_by END,
                  r.status, r.created_at, r.answered_at)
          ON CONFLICT (a, b) DO UPDATE SET
            status = CASE WHEN 'accepted' IN (f.status, EXCLUDED.status) THEN 'accepted' ELSE f.status END,
            answered_at = COALESCE(f.answered_at, EXCLUDED.answered_at),
            created_at = LEAST(f.created_at, EXCLUDED.created_at);
        cnt := cnt + 1;
      END LOOP;
      IF cnt > 0 THEN moved := moved || jsonb_build_object('friendships', cnt); END IF;
    END IF;

    -- Direct chats: one chat per pair of people.
    IF to_regclass('public.dm_chats') IS NOT NULL THEN
      FOR r IN SELECT d.id, d.pair FROM public.dm_chats d
               WHERE d.kind = 'direct' AND p_old::text = ANY (string_to_array(d.pair, ':')) LOOP
        SELECT i::uuid INTO other FROM unnest(string_to_array(r.pair, ':')) i WHERE i <> p_old::text LIMIT 1;
        IF other IS NULL OR other = p_new THEN
          DELETE FROM public.dm_chats d WHERE d.id = r.id;  -- a chat with oneself
          CONTINUE;
        END IF;
        SELECT d.id INTO chat FROM public.dm_chats d
          WHERE d.pair = LEAST(p_new, other)::text || ':' || GREATEST(p_new, other)::text;
        IF chat IS NULL THEN
          UPDATE public.dm_chats SET pair = LEAST(p_new, other)::text || ':' || GREATEST(p_new, other)::text
            WHERE id = r.id;
        ELSE
          -- Older messages are only shown from joined_at on.
          UPDATE public.dm_members m SET joined_at = LEAST(m.joined_at,
              (SELECT min(x.joined_at) FROM public.dm_members x WHERE x.chat_id = r.id)),
              -- What somebody emptied for themself stays hidden from them.
              cleared_at = GREATEST(m.cleared_at, (SELECT max(x.cleared_at) FROM public.dm_members x
                WHERE x.chat_id = r.id AND CASE WHEN x.profile_id = p_old THEN p_new ELSE x.profile_id END = m.profile_id))
            WHERE m.chat_id = chat;
          UPDATE public.dm_messages SET chat_id = chat WHERE chat_id = r.id;
          UPDATE public.dm_reactions SET chat_id = chat WHERE chat_id = r.id;
          DELETE FROM public.dm_chats d WHERE d.id = r.id;
        END IF;
      END LOOP;
    END IF;

    -- Open requests about the old account are settled by this.
    IF to_regclass('public.username_change_requests') IS NOT NULL THEN
      DELETE FROM public.username_change_requests WHERE profile_id = p_old AND status = 'pending';
    END IF;
    IF to_regclass('public.account_requests') IS NOT NULL THEN
      UPDATE public.account_requests SET status = 'approved', handled_by = p_by, handled_at = now()
        WHERE type = 'profile_link' AND status = 'pending' AND target_profile_id = p_old
          AND user_id = ANY (old_ids || new_ids);
    END IF;

    -- Everything else: each column that can hold an id of a person. An id is
    -- unique, so only entries of the old account match.
    FOR c IN
      SELECT t.oid::regclass AS tab, t.relname::text AS name, a.attname::text AS col,
        format_type(a.atttypid, NULL) AS typ,
        EXISTS (SELECT 1 FROM pg_catalog.pg_constraint k
          WHERE k.contype = 'f' AND k.conrelid = t.oid AND k.conkey = ARRAY[a.attnum]
            AND k.confrelid = 'auth.users'::regclass)
        OR (NOT EXISTS (SELECT 1 FROM pg_catalog.pg_constraint k
              WHERE k.contype = 'f' AND k.conrelid = t.oid AND k.conkey = ARRAY[a.attnum])
            AND COALESCE(pg_catalog.pg_get_expr(d.adbin, d.adrelid), '') LIKE '%uid()%') AS by_sign_in
      FROM pg_catalog.pg_class t
      JOIN pg_catalog.pg_attribute a ON a.attrelid = t.oid AND a.attnum > 0 AND NOT a.attisdropped AND a.attgenerated = ''
      LEFT JOIN pg_catalog.pg_attrdef d ON d.adrelid = t.oid AND d.adnum = a.attnum
      WHERE t.relnamespace = 'public'::regnamespace AND t.relkind IN ('r', 'p') AND NOT t.relispartition
        -- the log keeps what was true then; a live room ends by itself
        AND t.relname NOT IN ('profiles', 'profile_merges', 'admin_audit_log', 'admin_actions',
          'deleted_identities', 'admin_bans', 'admin_mutes', 'user_restrictions',
          'live_room_bans', 'live_room_joins', 'live_room_mutes', 'hand_raise_queue')
        AND (a.atttypid = 'uuid'::regtype
          OR (a.atttypid IN ('text'::regtype, 'varchar'::regtype)
              AND a.attname ~ '(^|_)(user|user_id|profile_id|owner_id|author_id|reporter_id|target_id|created_by)$'))
      ORDER BY t.relname, a.attnum
    LOOP
      aim := CASE WHEN c.col = 'legacy_user_id' THEN COALESCE(NULLIF(n.legacy_user_id, ''), o.legacy_user_id, p_new::text)
                  WHEN c.by_sign_in THEN new_auth::text ELSE p_new::text END;
      -- An old device id moves with the profile, those entries stay right.
      CONTINUE WHEN aim = ANY (old_ids);
      BEGIN
        EXECUTE format('UPDATE %s SET %I = $1::%s WHERE %I = ANY ($2::text[]::%s[])',
            c.tab, c.col, c.typ, c.col, c.typ)
          USING aim, CASE WHEN c.typ = 'uuid'
            THEN ARRAY(SELECT i FROM unnest(old_ids) i WHERE i ~ '^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$')
            ELSE old_ids END;
        GET DIAGNOSTICS cnt = ROW_COUNT;
      EXCEPTION WHEN unique_violation OR check_violation THEN
        -- Some of them exist twice: one by one. A trigger may move further
        -- rows, so look again until none is left.
        cnt := 0;
        FOR tries IN 1..5 LOOP
          why := NULL;
          FOR r IN EXECUTE format('SELECT ctid AS row, to_jsonb(x) AS j FROM %s x WHERE %I::text = ANY ($1)', c.tab, c.col)
              USING old_ids LOOP
            why := 'more';
            BEGIN
              EXECUTE format('UPDATE %s SET %I = $1::%s WHERE ctid = $2', c.tab, c.col, c.typ) USING aim, r.row;
              cnt := cnt + 1;
            EXCEPTION
              WHEN unique_violation THEN
                GET STACKED DIAGNOSTICS fill = CONSTRAINT_NAME;
                PERFORM public.merge_double_row(c.tab, r.row, c.col, aim, fill);
                doubles := doubles + 1;
                IF c.name NOT LIKE 'dm\_%' THEN
                  dropped := dropped || jsonb_build_object('table', c.name, 'row', r.j);
                END IF;
              WHEN check_violation THEN  -- both accounts in one entry, e.g. following oneself
                EXECUTE format('DELETE FROM %s WHERE ctid = $1', c.tab) USING r.row;
            END;
          END LOOP;
          EXIT WHEN why IS NULL;
        END LOOP;
      END;
      IF cnt > 0 THEN
        moved := jsonb_set(moved, ARRAY[c.name], to_jsonb(COALESCE((moved ->> c.name)::int, 0) + cnt));
      END IF;
    END LOOP;

    IF to_regclass('public.call_favourites') IS NOT NULL THEN
      DELETE FROM public.call_favourites WHERE owner_id::text = ANY (new_ids) AND person_id::text = ANY (new_ids);
    END IF;

    -- A block of either account ends a friendship of the other one.
    IF to_regclass('public.user_blocks') IS NOT NULL AND to_regclass('public.friendships') IS NOT NULL THEN
      DELETE FROM public.friendships f USING public.user_blocks b
        WHERE p_new IN (b.blocker, b.blocked) AND f.a = LEAST(b.blocker, b.blocked)
          AND f.b = GREATEST(b.blocker, b.blocked) AND f.status IN ('accepted', 'pending');
    END IF;

    -- The name next to older entries.
    IF COALESCE(o.username, '') <> '' AND COALESCE(n.username, '') <> ''
       AND lower(o.username) NOT IN ('anonym', 'mitglied', 'unbekannt', 'system') THEN
      FOR c IN
        SELECT t.oid::regclass AS tab, a.attname::text AS col
        FROM pg_catalog.pg_class t
        JOIN pg_catalog.pg_attribute a ON a.attrelid = t.oid AND a.attnum > 0 AND NOT a.attisdropped AND a.attgenerated = ''
        WHERE t.relnamespace = 'public'::regnamespace AND t.relkind IN ('r', 'p') AND NOT t.relispartition
          AND a.atttypid IN ('text'::regtype, 'varchar'::regtype)
          AND (a.attname IN ('username', 'author_username', 'owner_username')
            OR (t.relname = 'community_posts' AND a.attname = 'author'))
          AND t.relname NOT IN ('profiles', 'profile_merges', 'admin_audit_log', 'admin_actions',
            'deleted_identities', 'admin_bans', 'admin_mutes', 'user_restrictions', 'account_requests')
      LOOP
        BEGIN
          EXECUTE format('UPDATE %s SET %I = $1 WHERE %I = $2', c.tab, c.col, c.col) USING n.username, o.username;
        EXCEPTION WHEN unique_violation OR check_violation THEN NULL;  -- only a label
        END;
      END LOOP;
    END IF;

    -- The old account goes, with its sign-in. A sign-in that carries a
    -- profile of its own is left alone.
    row_json := to_jsonb(o);
    DELETE FROM public.profiles WHERE id = p_old;
    SELECT array_agg(u.id) INTO gone FROM auth.users u
      WHERE u.id::text = ANY (old_ids)
        AND NOT EXISTS (SELECT 1 FROM public.profiles p WHERE p.id = u.id OR p.auth_uid = u.id);
    DELETE FROM auth.users WHERE id = ANY (gone);

    -- Details the new profile does not have yet.
    SELECT string_agg(format('%1$I = COALESCE(%2$s, $1.%1$I)', a.attname,
        CASE WHEN a.atttypid IN ('text'::regtype, 'varchar'::regtype)
          THEN format('NULLIF(p.%I, '''')', a.attname) ELSE format('p.%I', a.attname) END), ', ')
      INTO fill FROM pg_catalog.pg_attribute a
      WHERE a.attrelid = 'public.profiles'::regclass AND a.attnum > 0 AND NOT a.attisdropped AND a.attgenerated = ''
        AND a.attname NOT IN ('id', 'username', 'display_name', 'role', 'auth_uid', 'xp', 'created_at', 'updated_at',
          'last_seen_at', 'is_banned', 'shadow_banned', 'muted_until', 'ban_reason', 'banned_at', 'banned_by');
    EXECUTE format('UPDATE public.profiles p SET %s, created_at = LEAST(p.created_at, $1.created_at) WHERE p.id = $2', fill)
      USING o, p_new;

    DELETE FROM public.profile_merges WHERE created_at < now() - interval '90 days';
    INSERT INTO public.profile_merges (old_id, new_id, old_profile, moved, dropped, merged_by, reason)
      VALUES (p_old, p_new, row_json, moved, dropped, left(COALESCE(p_by, ''), 80), left(COALESCE(p_reason, ''), 200));
    PERFORM set_config('wb.merging', 'off', true);
    IF p_commit IS NOT TRUE THEN
      RAISE EXCEPTION 'only a preview' USING ERRCODE = 'WB378';
    END IF;
  EXCEPTION WHEN SQLSTATE 'WB378' THEN NULL;
  END;

  RETURN jsonb_build_object(
    'result', CASE WHEN p_commit IS TRUE THEN 'merged' ELSE 'preview' END,
    'old', jsonb_build_object('id', o.id, 'username', o.username, 'points', COALESCE(o.xp, 0)),
    'new', jsonb_build_object('id', n.id, 'username', n.username, 'points', COALESCE(n.xp, 0)),
    'points_total', total, 'moved', moved, 'doubles', doubles);
END $$;
REVOKE ALL ON FUNCTION public.merge_profiles(uuid, uuid, text, text, boolean) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.merge_profiles(uuid, uuid, text, text, boolean) TO service_role;

-- ── 5. Tried once on the real tables and taken back, so that a fault shows
--      here and not in the dashboard. Names and ids stay out of the message.
--      The mark on the function keeps later runs of this file from trying
--      again; accounts with a block are skipped, they are no fault. ─────────
DO $$
DECLARE ids uuid[]; res text;
BEGIN
  IF obj_description('public.merge_profiles(uuid,uuid,text,text,boolean)'::regprocedure, 'pg_proc') = 'tried v378' THEN RETURN; END IF;
  SELECT array_agg(id ORDER BY xp DESC, id) INTO ids FROM (
    SELECT p.id, COALESCE(p.xp, 0) AS xp FROM public.profiles p JOIN auth.users u ON u.id = p.id
    WHERE public.role_rank(p.role) = 0
    ORDER BY COALESCE(p.xp, 0) DESC, p.id LIMIT 12) s;
  FOR i IN 2..COALESCE(cardinality(ids), 0) LOOP
    BEGIN
      res := public.merge_profiles(ids[i], ids[i - 1]) ->> 'result';
    EXCEPTION WHEN others THEN
      RAISE EXCEPTION 'merge_profiles trial: % %', SQLSTATE,
        regexp_replace(SQLERRM, '[0-9a-f]{8}-[0-9a-f-]{27}|"[^"]*@[^"]*"', '...', 'g');
    END;
    IF res = 'preview' THEN
      COMMENT ON FUNCTION public.merge_profiles(uuid, uuid, text, text, boolean) IS 'tried v378';
      RAISE NOTICE 'merge_profiles trial: ok';
      RETURN;
    END IF;
  END LOOP;
  RAISE NOTICE 'merge_profiles trial: no two free accounts, not tried';
END $$;

NOTIFY pgrst, 'reload schema';
