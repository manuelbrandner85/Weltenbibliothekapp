-- Tresor (v231): only the root admin and the people he unlocks read it, only
-- the root admin changes it. Runs in GitHub Actions against an empty test
-- database.
\set ON_ERROR_STOP on
SET client_encoding = 'UTF8';
DO $$ BEGIN CREATE ROLE anon; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE ROLE authenticated; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE ROLE service_role; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
CREATE SCHEMA auth;
GRANT USAGE ON SCHEMA auth TO anon, authenticated;
GRANT USAGE ON SCHEMA public TO anon, authenticated, service_role;
CREATE FUNCTION auth.uid() RETURNS uuid LANGUAGE sql STABLE AS
  $$ SELECT NULLIF(current_setting('test.uid', true), '')::uuid $$;
CREATE TABLE profiles (id uuid PRIMARY KEY, username text, display_name text, auth_uid uuid, role text);
GRANT SELECT ON profiles TO authenticated;

-- Stand-in for my_profile_id() of v228, same rules.
CREATE FUNCTION public.my_profile_id() RETURNS uuid
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT COALESCE((
    SELECT p.id FROM public.profiles p
    WHERE p.id = auth.uid() OR p.auth_uid = auth.uid()
    ORDER BY (p.auth_uid = auth.uid() AND p.role = 'root_admin') IS TRUE DESC,
      (p.id = auth.uid() AND COALESCE(p.username, '') NOT LIKE 'user\_%' AND COALESCE(p.username, '') <> '') DESC,
      (p.auth_uid = auth.uid()) IS TRUE DESC
    LIMIT 1), auth.uid())
$$;
GRANT EXECUTE ON FUNCTION public.my_profile_id() TO authenticated;

-- The root admin signs in with the account f1 bound to his main profile r1.
INSERT INTO profiles (id, username, display_name, auth_uid, role) VALUES
  ('00000000-0000-0000-0000-0000000000a1', 'Weltenbibliothek', 'Inhaber', '00000000-0000-0000-0000-0000000000f1', 'root_admin'),
  ('00000000-0000-0000-0000-0000000000b2', 'Ben', 'Ben', NULL, NULL),
  ('00000000-0000-0000-0000-0000000000c3', 'Clara', 'Clara', NULL, 'admin'),
  -- two people whose names differ only in case
  ('00000000-0000-0000-0000-0000000000d4', 'Dora', 'Dora M.', NULL, NULL),
  ('00000000-0000-0000-0000-0000000000e5', 'DORA', 'Dora K.', NULL, NULL);

-- Stand-in for the notice function: records who gets told.
CREATE TABLE test_notices (user_id uuid, title text, body text);
CREATE FUNCTION public.fn_insert_notification_both(p_user_id uuid, p_type text, p_title text, p_body text, p_data jsonb)
RETURNS void LANGUAGE sql SECURITY DEFINER AS $$
  INSERT INTO public.test_notices VALUES (p_user_id, p_title, p_body)
$$;

\ir ../migrations/20261220_v231_tresor.sql
\ir ../migrations/20261220_v232_tresor_interaktiv.sql
\ir ../migrations/20261221_v240_tresor_rede_deutsch.sql
\ir ../migrations/20261221_v241_tresor_zugang.sql
\ir ../migrations/20261221_v242_tresor_vergleiche_aufnahmen.sql
\ir ../migrations/20261221_v243_tresor_materie_deutschland.sql
\ir ../migrations/20261221_v244_tresor_energie_vorhang_ursprung.sql
\ir ../migrations/20261221_v245_tresor_personen_faelle.sql
-- Every push runs all files again, in order.
\ir ../migrations/20261220_v231_tresor.sql
\ir ../migrations/20261220_v232_tresor_interaktiv.sql
\ir ../migrations/20261221_v240_tresor_rede_deutsch.sql
\ir ../migrations/20261221_v240_tresor_rede_deutsch.sql
\ir ../migrations/20261221_v241_tresor_zugang.sql
\ir ../migrations/20261221_v241_tresor_zugang.sql
\ir ../migrations/20261221_v242_tresor_vergleiche_aufnahmen.sql
\ir ../migrations/20261221_v243_tresor_materie_deutschland.sql
\ir ../migrations/20261221_v244_tresor_energie_vorhang_ursprung.sql
\ir ../migrations/20261221_v245_tresor_personen_faelle.sql
\ir ../migrations/20261221_v242_tresor_vergleiche_aufnahmen.sql
\ir ../migrations/20261221_v243_tresor_materie_deutschland.sql
\ir ../migrations/20261221_v244_tresor_energie_vorhang_ursprung.sql
\ir ../migrations/20261221_v245_tresor_personen_faelle.sql

CREATE FUNCTION refused(p_sql text) RETURNS boolean LANGUAGE plpgsql AS $$
BEGIN
  EXECUTE p_sql;
  RETURN false;
EXCEPTION WHEN insufficient_privilege OR check_violation THEN
  RETURN true;
END $$;

DO $$ BEGIN
  ASSERT (SELECT count(*) FROM tresor_entries) >= 60, 'entries are there';
  ASSERT (SELECT count(*) FROM tresor_entries WHERE world = 'materie' AND section = 'Epstein-Akten') >= 10, 'Epstein files';
  ASSERT (SELECT count(DISTINCT world) FROM tresor_entries) = 4, 'all four worlds';
  ASSERT (SELECT count(*) FROM tresor_entries WHERE url !~ '^https://') = 0, 'only https';
  ASSERT (SELECT count(*) FROM tresor_entries WHERE search @@ plainto_tsquery('german', 'Abkommen')) >= 1, 'full text search';
  ASSERT (SELECT count(*) FROM tresor_links) >= 5, 'links with proof';
  -- v232 runs after v231, so the versions survive the second run.
  ASSERT jsonb_array_length((SELECT versions FROM tresor_entries WHERE id = 'jfk-2025')) = 6, 'versions survive';
  ASSERT jsonb_array_length((SELECT transcript FROM tresor_entries WHERE id = 'kennedy-rede-1961')) >= 50, 'transcript';
  ASSERT (SELECT count(*) FROM tresor_entries e, jsonb_array_elements(e.transcript) AS s(st)
    WHERE e.id = 'kennedy-rede-1961' AND length(st ->> 'de') > 10 AND st ->> 'text' <> ''
      AND (st ->> 't') IS NOT NULL) = 96, 'every part in German, English and with its time';
  ASSERT (SELECT transcript -> 0 ->> 'de' FROM tresor_entries WHERE id = 'kennedy-rede-1961') LIKE 'Ich möchte%'
     AND (SELECT transcript -> 95 ->> 'de' FROM tresor_entries WHERE id = 'kennedy-rede-1961') LIKE '%frei und unabhängig.',
    'German parts in the right order';
  ASSERT (SELECT media_url FROM tresor_entries WHERE id = 'kennedy-rede-1961') LIKE 'https://archive.org/%', 'media';
  ASSERT (SELECT count(*) FROM tresor_cases) >= 6, 'cases';
  ASSERT (SELECT count(DISTINCT world) FROM tresor_cases) >= 3, 'cases in several worlds';
  ASSERT (SELECT count(*) FROM tresor_cases c WHERE EXISTS (
    SELECT 1 FROM jsonb_array_elements(c.steps) AS s(st)
    WHERE NOT EXISTS (SELECT 1 FROM tresor_entries e WHERE e.id = st ->> 'akte')
       OR (st ->> 'richtig')::int >= jsonb_array_length(st -> 'antworten'))) = 0, 'every step has its proof';
  ASSERT (SELECT count(*) FROM tresor_entries WHERE full_text <> '') >= 10, 'full texts';
  ASSERT (SELECT count(*) FROM tresor_entries WHERE place_lat IS NULL) <= 10, 'most entries have a place';
  ASSERT (SELECT count(*) FROM test_notices) = 0, 'nobody follows yet';
END $$;

-- v242: pairs of blackened and open papers, recordings to read along.
DO $$ BEGIN
  ASSERT (SELECT count(*) FROM tresor_entries WHERE section = 'Schwärzungen im Vergleich') = 15, 'fifteen comparisons';
  ASSERT (SELECT count(*) FROM tresor_entries WHERE section = 'Schwärzungen im Vergleich'
    AND jsonb_array_length(versions) = 3
    AND versions -> 0 ->> 'url' <> versions -> 2 ->> 'url') = 15, 'each with real versions';
  ASSERT (SELECT count(*) FROM tresor_entries WHERE section = 'Tonbänder und Wochenschauen'
    AND media_url LIKE 'https://upload.wikimedia.org/%' AND jsonb_array_length(transcript) > 0) >= 20, 'recordings';
  ASSERT (SELECT count(*) FROM tresor_entries e, jsonb_array_elements(e.transcript) AS s(st)
    WHERE e.section = 'Tonbänder und Wochenschauen'
      AND (coalesce(st ->> 'de', '') = '' OR (st ->> 't') IS NULL)) = 0, 'every part in German with its time';
  ASSERT (SELECT count(*) FROM tresor_entries WHERE image_url <> '' AND
    (image_url !~ '^https://upload\.wikimedia\.org/' OR image_credit = '')) = 0, 'pictures with credit';
  ASSERT (SELECT tgenabled FROM pg_trigger WHERE tgname = 'tresor_entries_notify') = 'O', 'notices are on again';
END $$;

-- v245: people of the new files, links with proof and 22 more cases.
DO $$ BEGIN
  ASSERT (SELECT count(*) FROM tresor_people) >= 280, 'people and organisations';
  ASSERT (SELECT count(*) FROM tresor_people WHERE name = '' OR role = '' OR summary = '') = 0, 'everyone is explained';
  ASSERT (SELECT count(*) FROM tresor_links) >= 70, 'links with proof';
  ASSERT (SELECT count(*) FROM tresor_cases) = 30, 'thirty cases';
  ASSERT (SELECT count(DISTINCT world) FROM tresor_cases) = 4, 'cases in all worlds';
  ASSERT (SELECT count(*) FROM tresor_cases WHERE jsonb_array_length(steps) <> 3) = 0, 'three steps each';
  ASSERT (SELECT name FROM tresor_people WHERE id = 'braun') = 'Markus Braun', 'no mix-up of names';
  ASSERT (SELECT count(*) FROM tresor_people p WHERE NOT EXISTS (
    SELECT 1 FROM tresor_entry_people e WHERE e.person_id = p.id)) = 0, 'everyone has a file';
END $$;

-- v243: every new file tells its story, shows the other side and names a source.
DO $$ BEGIN
  ASSERT (SELECT count(*) FROM tresor_entries WHERE sort BETWEEN 5000 AND 6999) = 102, 'files on power and Germany';
  ASSERT (SELECT count(*) FROM tresor_entries WHERE sort BETWEEN 4000 AND 7999
    AND (summary = '' OR story = '' OR analysis = '' OR counter = '' OR sources = '[]'::jsonb)) = 0, 'no gaps';
  ASSERT (SELECT count(DISTINCT section) FROM tresor_entries WHERE sort BETWEEN 5000 AND 6999) >= 5, 'theme rooms';
  ASSERT (SELECT count(*) FROM tresor_entries WHERE sort BETWEEN 7000 AND 7999) = 76, 'files on pharma, church, cults and UFO';
  ASSERT (SELECT count(DISTINCT section) FROM tresor_entries WHERE sort BETWEEN 7000 AND 7999) >= 8, 'more theme rooms';
END $$;

SET ROLE authenticated;

-- ── An ordinary member sees nothing and changes nothing ───────────────────
SET test.uid = '00000000-0000-0000-0000-0000000000b2';
DO $$ BEGIN
  ASSERT (SELECT count(*) FROM tresor_entries) = 0, 'locked for members';
  ASSERT (SELECT count(*) FROM tresor_people) = 0, 'people locked too';
  ASSERT (SELECT count(*) FROM tresor_links) = 0, 'links locked too';
  ASSERT NOT (tresor_status() ->> 'allowed')::boolean, 'status says no';
  ASSERT tresor_grant('Ben') ->> 'error' LIKE 'Nur der Hauptadmin%', 'cannot unlock himself';
  ASSERT refused($q$INSERT INTO tresor_access (user_id) VALUES ('00000000-0000-0000-0000-0000000000b2')$q$), 'no back door';
END $$;

-- ── Another admin is no root admin ────────────────────────────────────────
SET test.uid = '00000000-0000-0000-0000-0000000000c3';
DO $$ BEGIN
  ASSERT (SELECT count(*) FROM tresor_entries) = 0, 'admins are locked as well';
  ASSERT tresor_grant('Clara') ->> 'error' IS NOT NULL, 'admin cannot unlock';
END $$;

-- ── The root admin, signed in with his bound account ──────────────────────
SET test.uid = '00000000-0000-0000-0000-0000000000f1';
DO $$ BEGIN
  ASSERT (tresor_status() ->> 'root')::boolean, 'root is recognised';
  ASSERT (SELECT count(*) FROM tresor_entries) >= 60, 'root reads all';
  ASSERT tresor_grant('nobody') ->> 'error' LIKE 'Diesen Benutzernamen%', 'unknown name';
  ASSERT tresor_grant('Weltenbibliothek') ->> 'error' LIKE 'Der Hauptadmin%', 'root needs no unlock';
  ASSERT (tresor_grant(' ben ') ->> 'ok')::boolean, 'one profile in any case';
  ASSERT (tresor_grant('Ben') ->> 'ok')::boolean, 'twice does no harm';
  ASSERT tresor_grant('dora') ->> 'error' LIKE 'Mehrere Profile%', 'never guesses between two';
  ASSERT (SELECT count(*) FROM tresor_access WHERE user_id IN
    ('00000000-0000-0000-0000-0000000000d4', '00000000-0000-0000-0000-0000000000e5')) = 0, 'nobody unlocked by the guess';
  ASSERT (tresor_grant('Dora') ->> 'ok')::boolean, 'exact name wins';
  ASSERT (SELECT count(*) FROM tresor_access WHERE user_id = '00000000-0000-0000-0000-0000000000d4') = 1, 'the right Dora';
  ASSERT (SELECT count(*) FROM tresor_search('dor')) = 2, 'both in the list';
  ASSERT (SELECT count(*) FROM tresor_search('dor') WHERE unlocked) = 1, 'list shows who is in';
  ASSERT (SELECT count(*) FROM tresor_search('d')) = 0, 'two letters at least';
  ASSERT (tresor_grant_user('00000000-0000-0000-0000-0000000000e5') ->> 'ok')::boolean, 'unlock from the list';
  ASSERT tresor_grant_user('00000000-0000-0000-0000-000000000099') ->> 'error' IS NOT NULL, 'unknown profile';
  ASSERT tresor_grant_user('00000000-0000-0000-0000-0000000000a1') ->> 'error' LIKE 'Der Hauptadmin%', 'root by id';
  ASSERT (SELECT count(*) FROM tresor_access_list()) = 3, 'list of unlocked people';
END $$;
UPDATE tresor_entries SET summary = summary WHERE id = 'cryptome';

-- ── Ben now reads, but still writes nothing ───────────────────────────────
SET test.uid = '00000000-0000-0000-0000-0000000000b2';
DO $$ BEGIN
  ASSERT (tresor_status() ->> 'allowed')::boolean, 'status says yes';
  ASSERT (SELECT count(*) FROM tresor_entries) >= 60, 'unlocked member reads';
  ASSERT (SELECT count(*) FROM tresor_access_list()) = 0, 'list only for root';
  ASSERT (SELECT count(*) FROM tresor_search('dor')) = 0, 'search only for root';
  ASSERT tresor_grant_user('00000000-0000-0000-0000-0000000000c3') ->> 'error' IS NOT NULL, 'no unlocking by id';
  ASSERT (SELECT count(*) FROM tresor_access) = 1, 'sees his own unlock';
END $$;
UPDATE tresor_entries SET title = 'x' WHERE id = 'cryptome';
DELETE FROM tresor_entries WHERE id = 'cryptome';
SET test.uid = '00000000-0000-0000-0000-0000000000f1';
DO $$ BEGIN
  ASSERT (SELECT title FROM tresor_entries WHERE id = 'cryptome') = 'Cryptome', 'member changed nothing';
  ASSERT (tresor_revoke('00000000-0000-0000-0000-0000000000b2') ->> 'ok')::boolean, 'lock again';
END $$;
SET test.uid = '00000000-0000-0000-0000-0000000000b2';
DO $$ BEGIN
  ASSERT (SELECT count(*) FROM tresor_entries) = 0, 'locked again';
END $$;

-- ── v232: pinboards, chat, follows, cases, search ─────────────────────────
SET test.uid = '00000000-0000-0000-0000-0000000000f1';
DO $$ BEGIN
  ASSERT (tresor_grant_user('00000000-0000-0000-0000-0000000000b2') ->> 'ok')::boolean, 'Ben unlocked again';
END $$;

-- Ben works on his own board.
SET test.uid = '00000000-0000-0000-0000-0000000000b2';
INSERT INTO tresor_boards (title, owner) VALUES ('Akte Test', '00000000-0000-0000-0000-0000000000a1');
INSERT INTO tresor_board_items (board_id, kind, ref, x, y)
  SELECT id, 'akte', 'northwoods-original', 40, 40 FROM tresor_boards WHERE title = 'Akte Test';
INSERT INTO tresor_board_items (board_id, kind, ref, x, y)
  SELECT id, 'person', 'lemnitzer', 300, 60 FROM tresor_boards WHERE title = 'Akte Test';
INSERT INTO tresor_board_threads (board_id, from_item, to_item, label)
  SELECT b.id, (SELECT id FROM tresor_board_items WHERE ref = 'northwoods-original'),
         (SELECT id FROM tresor_board_items WHERE ref = 'lemnitzer'), 'unterschrieb'
  FROM tresor_boards b WHERE b.title = 'Akte Test';
INSERT INTO tresor_follows (topic) VALUES ('alles'), ('rubrik:Machenschaften');
INSERT INTO tresor_chat (body, author) VALUES ('Wer kennt die Vorlage?', '00000000-0000-0000-0000-0000000000a1');
DO $$ BEGIN
  ASSERT (SELECT owner FROM tresor_boards WHERE title = 'Akte Test') = '00000000-0000-0000-0000-0000000000b2', 'board belongs to Ben';
  ASSERT (tresor_status() ->> 'me') = '00000000-0000-0000-0000-0000000000b2', 'status names the profile';
  ASSERT (SELECT owner_name FROM tresor_boards WHERE title = 'Akte Test') = 'Ben', 'owner name';
  ASSERT (SELECT count(*) FROM tresor_board_items) = 2, 'two items';
  ASSERT (SELECT count(*) FROM tresor_board_threads) = 1, 'one thread';
  ASSERT (SELECT author FROM tresor_chat) = '00000000-0000-0000-0000-0000000000b2', 'chat author cannot be faked';
  ASSERT (SELECT author_name FROM tresor_chat) = 'Ben', 'chat name';
  ASSERT (SELECT count(*) FROM tresor_cases) >= 6, 'unlocked member reads cases';
  ASSERT (SELECT count(*) FROM tresor_find('Kuba Guantanamo') WHERE id = 'northwoods-original') = 1, 'full text finds';
  ASSERT (SELECT snippet FROM tresor_find('Guantanamo') WHERE id = 'northwoods-original') LIKE '%«%»%', 'hits are marked';
  ASSERT (SELECT count(*) FROM tresor_find('x')) = 0, 'two letters at least';
  ASSERT refused($q$INSERT INTO tresor_board_threads (board_id, from_item, to_item)
    SELECT board_id, id, id FROM tresor_board_items LIMIT 1$q$), 'no thread to itself';
  ASSERT refused($q$INSERT INTO tresor_board_items (board_id, kind, ref)
    SELECT id, 'bild', 'http://example.org/a.jpg' FROM tresor_boards LIMIT 1$q$), 'pictures only over https';
  ASSERT refused($q$INSERT INTO tresor_board_items (board_id, kind, ref)
    SELECT id, 'bild', 'https://tracker.example.com/pixel.png' FROM tresor_boards LIMIT 1$q$), 'no picture from unknown hosts';
  ASSERT refused($q$INSERT INTO tresor_board_items (board_id, kind, ref)
    SELECT id, 'bild', 'https://upload.wikimedia.org.evil.example/x.png' FROM tresor_boards LIMIT 1$q$), 'no look-alike host';
  ASSERT refused($q$INSERT INTO tresor_board_items (board_id, kind, ref)
    SELECT id, 'bild', 'https://adtviduaftdquvfjpojb.supabase.co/rest/v1/profiles' FROM tresor_boards LIMIT 1$q$), 'storage only, public pictures';
  ASSERT NOT refused($q$INSERT INTO tresor_board_items (board_id, kind, ref)
    SELECT id, 'bild', 'https://upload.wikimedia.org/wikipedia/commons/a/a9/Example.jpg' FROM tresor_boards LIMIT 1$q$), 'Wikimedia picture allowed';
  ASSERT NOT refused($q$INSERT INTO tresor_board_items (board_id, kind, ref)
    SELECT id, 'bild', 'https://ia800300.us.archive.org/1/items/x/x.jpg' FROM tresor_boards LIMIT 1$q$), 'archive.org picture allowed';
  ASSERT refused($q$INSERT INTO tresor_board_items (board_id, kind, ref)
    SELECT id, 'bild', 'https://web.archive.org/web/2020/https://tracker.example/p.png' FROM tresor_boards LIMIT 1$q$), 'no replay of foreign pages';
  ASSERT refused($q$INSERT INTO tresor_board_items (board_id, kind, ref)
    SELECT id, 'bild', 'https://archive.org/details/x' FROM tresor_boards LIMIT 1$q$), 'archive.org only downloads';
  ASSERT NOT refused($q$INSERT INTO tresor_board_items (board_id, kind, ref)
    SELECT id, 'bild', 'https://archive.org/services/img/x' FROM tresor_boards LIMIT 1$q$), 'archive.org cover allowed';
  DELETE FROM tresor_board_items WHERE kind = 'bild';
  ASSERT refused($q$INSERT INTO tresor_follows (user_id, topic) VALUES ('00000000-0000-0000-0000-0000000000d4', 'alles')$q$), 'follows only for oneself';
END $$;

-- Dora is unlocked too, but the board is still private.
SET test.uid = '00000000-0000-0000-0000-0000000000d4';
DO $$ BEGIN
  ASSERT (SELECT count(*) FROM tresor_boards) = 0, 'private board hidden';
  ASSERT (SELECT count(*) FROM tresor_board_items) = 0, 'its items hidden';
  ASSERT (SELECT count(*) FROM tresor_chat) = 1, 'the chat is shared';
END $$;
INSERT INTO tresor_follows (topic) VALUES ('welt:materie');
DELETE FROM tresor_chat;

-- Ben shares the board: now everybody with access investigates together.
SET test.uid = '00000000-0000-0000-0000-0000000000b2';
UPDATE tresor_boards SET shared = true WHERE title = 'Akte Test';
SET test.uid = '00000000-0000-0000-0000-0000000000d4';
INSERT INTO tresor_board_items (board_id, kind, body, x, y)
  SELECT id, 'notiz', 'Siehe Freigabe 1997', 120, 200 FROM tresor_boards WHERE title = 'Akte Test';
UPDATE tresor_boards SET title = 'Doras Akte';
DELETE FROM tresor_boards;
DO $$ BEGIN
  ASSERT (SELECT count(*) FROM tresor_boards) = 1, 'shared board visible';
  ASSERT (SELECT count(*) FROM tresor_board_items) = 3, 'Dora adds a note';
  ASSERT (SELECT title FROM tresor_boards) = 'Akte Test', 'only the owner renames';
  ASSERT (SELECT count(*) FROM tresor_chat) = 1, 'nobody deletes the messages of others';
  ASSERT refused($q$INSERT INTO tresor_boards (title, owner, shared) VALUES ('x', '00000000-0000-0000-0000-0000000000a1', true)$q$) IS FALSE, 'own board, owner set by the server';
END $$;

-- Clara was never unlocked: nothing of all that.
SET test.uid = '00000000-0000-0000-0000-0000000000c3';
DO $$ BEGIN
  ASSERT (SELECT count(*) FROM tresor_boards) = 0, 'no boards without access';
  ASSERT (tresor_status() ->> 'me') IS NULL, 'no profile id without access';
  ASSERT (SELECT count(*) FROM tresor_board_items) = 0, 'no items without access';
  ASSERT (SELECT count(*) FROM tresor_chat) = 0, 'no chat without access';
  ASSERT (SELECT count(*) FROM tresor_cases) = 0, 'no cases without access';
  ASSERT (SELECT count(*) FROM tresor_find('Guantanamo')) = 0, 'no search without access';
  ASSERT refused($q$INSERT INTO tresor_chat (body) VALUES ('hallo')$q$), 'no writing in the chat';
  ASSERT refused($q$INSERT INTO tresor_follows (topic) VALUES ('alles')$q$), 'no following';
  ASSERT refused($q$INSERT INTO tresor_boards (title) VALUES ('x')$q$), 'no boards';
END $$;

-- A new entry tells the followers who may still open the Tresor.
SET test.uid = '00000000-0000-0000-0000-0000000000f1';
DO $$ BEGIN
  ASSERT (tresor_revoke('00000000-0000-0000-0000-0000000000d4') ->> 'ok')::boolean, 'Dora locked';
END $$;
INSERT INTO tresor_entries (id, world, section, kind, title, url)
  VALUES ('test-neu', 'materie', 'Machenschaften', 'dokument', 'Neue Akte', 'https://example.org/');
-- The notice table is a test stub, read it as its owner.
RESET ROLE;
DO $$ BEGIN
  ASSERT (SELECT count(*) FROM test_notices) = 1, 'one notice, not two, and none for Dora';
  ASSERT (SELECT user_id FROM test_notices) = '00000000-0000-0000-0000-0000000000b2', 'Ben is told';
  ASSERT (SELECT body FROM test_notices) LIKE 'Neue Akte%', 'notice names the entry';
END $$;
SET ROLE authenticated;
DELETE FROM tresor_chat;
DELETE FROM tresor_entries WHERE id = 'test-neu';
DO $$ BEGIN
  ASSERT (SELECT count(*) FROM tresor_chat) = 0, 'root removes messages';
  ASSERT (SELECT count(*) FROM tresor_boards) = 2, 'root sees the shared boards';
END $$;
SET test.uid = '00000000-0000-0000-0000-0000000000d4';
DO $$ BEGIN
  ASSERT (SELECT count(*) FROM tresor_boards) = 0, 'locked again: shared board gone';
  ASSERT (SELECT count(*) FROM tresor_follows) = 0, 'locked again: own follows hidden';
END $$;

-- ── v241: asking for access, reading, photos ──────────────────────────────
RESET ROLE;
DELETE FROM test_notices;
SET ROLE authenticated;
-- Clara asks. The second tap changes nothing.
SET test.uid = '00000000-0000-0000-0000-0000000000c3';
DO $$ BEGIN
  ASSERT tresor_status() ->> 'request' = '', 'nothing asked yet';
  ASSERT (tresor_request(' Ich recherchiere zu MKULTRA. ') ->> 'ok')::boolean, 'Clara asks';
  ASSERT (tresor_request('noch einmal') ->> 'again')::boolean, 'only one request';
  ASSERT tresor_status() ->> 'request' = 'offen', 'status shows the open request';
  ASSERT NOT (tresor_status() ->> 'allowed')::boolean, 'asking opens nothing';
  ASSERT (SELECT count(*) FROM tresor_entries) = 0, 'still no entries';
  ASSERT (SELECT count(*) FROM tresor_request_list()) = 0, 'list only for root';
  ASSERT tresor_decide('00000000-0000-0000-0000-0000000000c3', true) ->> 'error' LIKE 'Nur der Hauptadmin%', 'nobody answers his own request';
  ASSERT refused($q$UPDATE tresor_requests SET status = 'ja'$q$), 'no writing past the function';
  ASSERT refused($q$INSERT INTO tresor_reads VALUES ('00000000-0000-0000-0000-0000000000c3', 'cryptome')$q$), 'no direct writing';
  ASSERT refused($q$SELECT tresor_tell('00000000-0000-0000-0000-0000000000b2', 'x', 'x', 'x')$q$), 'nobody sends notices himself';
  ASSERT NOT tresor_mark('akte', 'cryptome'), 'no reading without access';
  ASSERT (SELECT count(*) FROM tresor_requests) = 1, 'sees the own request';
END $$;
SET test.uid = '00000000-0000-0000-0000-0000000000d4';
DO $$ BEGIN
  ASSERT (SELECT count(*) FROM tresor_requests) = 0, 'requests of others are private';
  ASSERT (tresor_request('') ->> 'ok')::boolean, 'Dora asks without a word';
END $$;
SET test.uid = '00000000-0000-0000-0000-0000000000b2';
DO $$ BEGIN
  ASSERT tresor_request('x') ->> 'error' LIKE '%schon offen%', 'Ben is in already';
  ASSERT tresor_mark('akte', 'cryptome') AND tresor_mark('akte', 'cryptome'), 'read counts once';
  ASSERT NOT tresor_mark('akte', 'gibt-es-nicht'), 'unknown entry';
  ASSERT tresor_mark('fall', 'fall-northwoods'), 'solved case';
  ASSERT tresor_progress() = '{"read": ["cryptome"], "solved": ["fall-northwoods"]}'::jsonb, 'progress of Ben';
END $$;
SET test.uid = '00000000-0000-0000-0000-0000000000f1';
DO $$ BEGIN
  ASSERT (SELECT count(*) FROM tresor_request_list()) = 2, 'root sees both requests';
  ASSERT (SELECT message FROM tresor_request_list() WHERE username = 'Clara') = 'Ich recherchiere zu MKULTRA.', 'with the message';
  ASSERT tresor_progress() ->> 'read' = '[]', 'progress is per person';
  ASSERT (tresor_decide('00000000-0000-0000-0000-0000000000c3', true) ->> 'ok')::boolean, 'yes for Clara';
  ASSERT (tresor_decide('00000000-0000-0000-0000-0000000000d4', false) ->> 'ok')::boolean, 'no for Dora';
  ASSERT tresor_decide('00000000-0000-0000-0000-0000000000d4', true) ->> 'error' LIKE '%schon beantwortet%', 'answered once';
  ASSERT (SELECT count(*) FROM tresor_request_list()) = 0, 'nothing left';
  ASSERT refused($q$UPDATE tresor_entries SET image_url = 'https://tracker.example/p.png', image_credit = 'x' WHERE id = 'cryptome'$q$), 'no picture from unknown hosts';
  ASSERT refused($q$UPDATE tresor_entries SET image_url = 'https://upload.wikimedia.org/a.jpg' WHERE id = 'cryptome'$q$), 'no picture without credit';
  ASSERT NOT refused($q$UPDATE tresor_entries SET image_url = 'https://upload.wikimedia.org/a.jpg', image_credit = 'NARA, gemeinfrei', story = 'Lang.' WHERE id = 'cryptome'$q$), 'picture with credit';
END $$;
SET test.uid = '00000000-0000-0000-0000-0000000000c3';
DO $$ BEGIN
  ASSERT (tresor_status() ->> 'allowed')::boolean, 'Clara is in';
  ASSERT (SELECT count(*) FROM tresor_entries) >= 60, 'Clara reads';
END $$;
SET test.uid = '00000000-0000-0000-0000-0000000000d4';
DO $$ BEGIN
  ASSERT tresor_status() ->> 'request' = 'nein', 'Dora sees the answer';
  ASSERT tresor_request('bitte') ->> 'error' LIKE '%zwei Wochen%', 'not at once again';
END $$;
RESET ROLE;
DO $$ BEGIN
  ASSERT (SELECT count(*) FROM test_notices WHERE title = 'Anfrage für den Tresor'
    AND user_id = '00000000-0000-0000-0000-0000000000a1') = 2, 'root is told once per request';
  ASSERT (SELECT count(*) FROM test_notices WHERE title = 'Der Tresor ist offen'
    AND user_id = '00000000-0000-0000-0000-0000000000c3') = 1, 'Clara is told';
  ASSERT (SELECT count(*) FROM test_notices WHERE title = 'Der Tresor bleibt zu'
    AND user_id = '00000000-0000-0000-0000-0000000000d4') = 1, 'Dora is told';
  ASSERT (SELECT count(*) FROM test_notices) = 4, 'nobody else';
  UPDATE tresor_requests SET decided_at = now() - interval '15 days' WHERE status = 'nein';
END $$;
SET ROLE authenticated;
DO $$ BEGIN
  ASSERT (tresor_request('noch einmal') ->> 'ok')::boolean, 'two weeks later she may ask again';
  ASSERT tresor_status() ->> 'request' = 'offen', 'open again';
END $$;

-- ── Signed out ────────────────────────────────────────────────────────────
SET test.uid = '';
DO $$ BEGIN
  ASSERT (SELECT count(*) FROM tresor_entries) = 0, 'signed out sees nothing';
  ASSERT tresor_request('x') ->> 'error' LIKE 'Bitte melde%', 'signed out cannot ask';
END $$;
RESET ROLE;

-- The Epstein room: read only by the unlocked, changed only by the root admin.
\ir ../migrations/20261221_v246_tresor_epstein_raum.sql
\ir ../migrations/20261221_v246_tresor_epstein_raum.sql
DO $$ BEGIN
  ASSERT (SELECT count(DISTINCT part) FROM tresor_room_items) = 5, 'all five parts filled';
  ASSERT (SELECT count(*) FROM tresor_entries e JOIN tresor_room_items i USING (id)
          WHERE i.part = 'mail' AND e.full_text <> '' AND e.excerpt <> '')
       = (SELECT count(*) FROM tresor_room_items WHERE part = 'mail'), 'every message is a file';
  ASSERT NOT EXISTS (SELECT 1 FROM tresor_room_items i, jsonb_array_elements_text(i.data -> 'ziele') z
                     WHERE i.part = 'flug' AND NOT EXISTS (
                       SELECT 1 FROM tresor_room_items o WHERE o.id = 'epstein-flug-' || z)),
    'every route ends at a known place';
END $$;
-- Clara was let in above, Dora was not: she stands for a locked out admin.
UPDATE profiles SET role = 'admin' WHERE id = '00000000-0000-0000-0000-0000000000d4';
SET test.uid = '00000000-0000-0000-0000-0000000000d4';
SET ROLE authenticated;
DO $$ BEGIN
  ASSERT (SELECT count(*) FROM tresor_room_items) = 0, 'an admin who is not unlocked sees nothing';
  BEGIN
    INSERT INTO tresor_room_items (id, part, title, source_title, source_url)
      VALUES ('x', 'zeit', 'x', 'x', 'https://example.org');
    RAISE EXCEPTION 'insert must fail';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
END $$;
RESET ROLE;
SET test.uid = '00000000-0000-0000-0000-0000000000f1';
SET ROLE authenticated;
DO $$ BEGIN
  ASSERT (SELECT count(*) FROM tresor_room_items) > 50, 'the root admin reads the room';
END $$;
RESET ROLE;

-- The exhibits (v261): same readers, a source with every statement, found by
-- the search, and a repeated fill changes nothing.
\ir ../migrations/20261222_v261_tresor_exhibits.sql
\ir ../migrations/20261222_v261_tresor_exhibits.sql
-- All generated parts load, twice, and every file gets its exhibits.
\ir ../migrations/20261222_v290_tresor_exhibits_01.sql
\ir ../migrations/20261222_v291_tresor_exhibits_02.sql
\ir ../migrations/20261222_v292_tresor_exhibits_03.sql
\ir ../migrations/20261222_v293_tresor_exhibits_04.sql
\ir ../migrations/20261222_v294_tresor_exhibits_05.sql
\ir ../migrations/20261222_v295_tresor_exhibits_06.sql
\ir ../migrations/20261222_v296_tresor_exhibits_07.sql
\ir ../migrations/20261222_v297_tresor_exhibits_08.sql
\ir ../migrations/20261222_v298_tresor_exhibits_09.sql
\ir ../migrations/20261222_v299_tresor_exhibits_10.sql
\ir ../migrations/20261223_v310_tresor_tief1_01a.sql
\ir ../migrations/20261223_v310_tresor_tief1_01b.sql
\ir ../migrations/20261223_v311_tresor_tief1_02a.sql
\ir ../migrations/20261223_v311_tresor_tief1_02b.sql
\ir ../migrations/20261223_v312_tresor_tief1_03a.sql
\ir ../migrations/20261223_v312_tresor_tief1_03b.sql
\ir ../migrations/20261223_v313_tresor_tief1_04a.sql
\ir ../migrations/20261223_v313_tresor_tief1_04b.sql
\ir ../migrations/20261223_v314_tresor_tief1_05a.sql
\ir ../migrations/20261223_v315_tresor_tief1_06a.sql
\ir ../migrations/20261223_v315_tresor_tief1_06b.sql
\ir ../migrations/20261223_v316_tresor_tief1_07a.sql
\ir ../migrations/20261223_v316_tresor_tief1_07b.sql
\ir ../migrations/20261223_v317_tresor_tief1_08a.sql
\ir ../migrations/20261223_v317_tresor_tief1_08b.sql
\ir ../migrations/20261223_v318_tresor_tief1_09a.sql
\ir ../migrations/20261223_v318_tresor_tief1_09b.sql
\ir ../migrations/20261223_v319_tresor_tief1_10a.sql
\ir ../migrations/20261223_v320_tresor_tief2_01a.sql
\ir ../migrations/20261223_v320_tresor_tief2_01b.sql
\ir ../migrations/20261223_v321_tresor_tief2_02a.sql
\ir ../migrations/20261223_v321_tresor_tief2_02b.sql
\ir ../migrations/20261223_v322_tresor_tief2_03a.sql
\ir ../migrations/20261223_v322_tresor_tief2_03b.sql
\ir ../migrations/20261223_v323_tresor_tief2_04a.sql
\ir ../migrations/20261223_v323_tresor_tief2_04b.sql
\ir ../migrations/20261223_v324_tresor_tief2_05a.sql
\ir ../migrations/20261223_v324_tresor_tief2_05b.sql
\ir ../migrations/20261223_v325_tresor_tief2_06a.sql
\ir ../migrations/20261223_v325_tresor_tief2_06b.sql
\ir ../migrations/20261223_v326_tresor_tief2_07a.sql
\ir ../migrations/20261223_v326_tresor_tief2_07b.sql
\ir ../migrations/20261223_v327_tresor_tief2_08a.sql
\ir ../migrations/20261223_v327_tresor_tief2_08b.sql
\ir ../migrations/20261223_v328_tresor_tief2_09a.sql
\ir ../migrations/20261223_v328_tresor_tief2_09b.sql
\ir ../migrations/20261223_v329_tresor_tief2_10a.sql
\ir ../migrations/20261223_v329_tresor_tief2_10b.sql
\ir ../migrations/20261223_v329_tresor_tief2_zz_cleanup.sql
CREATE TEMP TABLE before_repeat AS SELECT count(*) AS n FROM tresor_exhibits;
\ir ../migrations/20261222_v290_tresor_exhibits_01.sql
\ir ../migrations/20261222_v291_tresor_exhibits_02.sql
\ir ../migrations/20261222_v292_tresor_exhibits_03.sql
\ir ../migrations/20261222_v293_tresor_exhibits_04.sql
\ir ../migrations/20261222_v294_tresor_exhibits_05.sql
\ir ../migrations/20261222_v295_tresor_exhibits_06.sql
\ir ../migrations/20261222_v296_tresor_exhibits_07.sql
\ir ../migrations/20261222_v297_tresor_exhibits_08.sql
\ir ../migrations/20261222_v298_tresor_exhibits_09.sql
\ir ../migrations/20261222_v299_tresor_exhibits_10.sql
\ir ../migrations/20261223_v310_tresor_tief1_01a.sql
\ir ../migrations/20261223_v310_tresor_tief1_01b.sql
\ir ../migrations/20261223_v311_tresor_tief1_02a.sql
\ir ../migrations/20261223_v311_tresor_tief1_02b.sql
\ir ../migrations/20261223_v312_tresor_tief1_03a.sql
\ir ../migrations/20261223_v312_tresor_tief1_03b.sql
\ir ../migrations/20261223_v313_tresor_tief1_04a.sql
\ir ../migrations/20261223_v313_tresor_tief1_04b.sql
\ir ../migrations/20261223_v314_tresor_tief1_05a.sql
\ir ../migrations/20261223_v315_tresor_tief1_06a.sql
\ir ../migrations/20261223_v315_tresor_tief1_06b.sql
\ir ../migrations/20261223_v316_tresor_tief1_07a.sql
\ir ../migrations/20261223_v316_tresor_tief1_07b.sql
\ir ../migrations/20261223_v317_tresor_tief1_08a.sql
\ir ../migrations/20261223_v317_tresor_tief1_08b.sql
\ir ../migrations/20261223_v318_tresor_tief1_09a.sql
\ir ../migrations/20261223_v318_tresor_tief1_09b.sql
\ir ../migrations/20261223_v319_tresor_tief1_10a.sql
\ir ../migrations/20261223_v320_tresor_tief2_01a.sql
\ir ../migrations/20261223_v320_tresor_tief2_01b.sql
\ir ../migrations/20261223_v321_tresor_tief2_02a.sql
\ir ../migrations/20261223_v321_tresor_tief2_02b.sql
\ir ../migrations/20261223_v322_tresor_tief2_03a.sql
\ir ../migrations/20261223_v322_tresor_tief2_03b.sql
\ir ../migrations/20261223_v323_tresor_tief2_04a.sql
\ir ../migrations/20261223_v323_tresor_tief2_04b.sql
\ir ../migrations/20261223_v324_tresor_tief2_05a.sql
\ir ../migrations/20261223_v324_tresor_tief2_05b.sql
\ir ../migrations/20261223_v325_tresor_tief2_06a.sql
\ir ../migrations/20261223_v325_tresor_tief2_06b.sql
\ir ../migrations/20261223_v326_tresor_tief2_07a.sql
\ir ../migrations/20261223_v326_tresor_tief2_07b.sql
\ir ../migrations/20261223_v327_tresor_tief2_08a.sql
\ir ../migrations/20261223_v327_tresor_tief2_08b.sql
\ir ../migrations/20261223_v328_tresor_tief2_09a.sql
\ir ../migrations/20261223_v328_tresor_tief2_09b.sql
\ir ../migrations/20261223_v329_tresor_tief2_10a.sql
\ir ../migrations/20261223_v329_tresor_tief2_10b.sql
\ir ../migrations/20261223_v329_tresor_tief2_zz_cleanup.sql
DO $$ BEGIN
  ASSERT (SELECT count(*) FROM tresor_exhibits) = (SELECT n FROM before_repeat), 'a repeated load adds nothing';
  ASSERT (SELECT count(*) FROM tresor_exhibits) > 7500, 'no exhibit points to a file that does not exist';
  ASSERT (SELECT count(DISTINCT entry_id) FROM tresor_exhibits) >= 285, 'nearly every file has exhibits';
  ASSERT (SELECT count(*) FROM tresor_entries WHERE id = 'olson' AND full_text <> '') = 1, 'a released original fills an empty full text';
  ASSERT (SELECT count(*) FROM tresor_entries WHERE id = 'mkultra-rockefeller' AND full_text LIKE 'Die Rockefeller-Kommission%') = 1, 'an existing full text stays';
  ASSERT NOT EXISTS (SELECT 1 FROM tresor_exhibits WHERE id IN ('ton-oswald-43', 'trotzki-65', 'theranos-64')), 'removed doubles stay removed';
  ASSERT (SELECT count(*) FROM tresor_entries WHERE id = 'pius' AND full_text LIKE '%ANSPRACHE VON PAPST FRANZISKUS%') = 0, 'a protected text is not stored';
END $$;
DELETE FROM tresor_exhibits;
DO $$
DECLARE r jsonb := '[{"id":"northwoods-original-t1","e":"northwoods-original","p":"kapitel","s":10,"t":"Probe","b":"Der Quastenflosser im Kapitel","q":"Archiv","u":"https://example.org/a"},
  {"id":"northwoods-original-t2","e":"northwoods-original","p":"nachricht","s":20,"t":"Brief","b":"Text","q":"Archiv","u":"https://example.org/a","x":{"form":"brief"}},
  {"id":"gibt-es-nicht-t1","e":"gibt-es-nicht","p":"kapitel","s":10,"t":"Probe","u":"https://example.org/a"}]';
BEGIN
  ASSERT tresor_fill_exhibits(r) = 2, 'two rows, the one without a file is left out';
  ASSERT tresor_fill_exhibits(r) = 0, 'a repeated fill changes nothing';
  ASSERT tresor_fill_exhibits(jsonb_set(r, '{0,t}', '"Neu"')) = 1, 'a changed row is updated';
END $$;
DO $$ BEGIN
  BEGIN
    INSERT INTO tresor_exhibits (id, entry_id, part, title) VALUES ('q1', 'northwoods-original', 'kapitel', 'ohne Quelle');
    RAISE EXCEPTION 'must fail without a source';
  EXCEPTION WHEN check_violation THEN NULL; END;
  BEGIN
    INSERT INTO tresor_exhibits (id, entry_id, part, title, image_url)
      VALUES ('q2', 'northwoods-original', 'bild', 'ohne Nachweis', 'https://upload.wikimedia.org/a.jpg');
    RAISE EXCEPTION 'must fail without a credit';
  EXCEPTION WHEN check_violation THEN NULL; END;
END $$;
SET test.uid = '00000000-0000-0000-0000-0000000000d4';
SET ROLE authenticated;
DO $$ BEGIN
  ASSERT (SELECT count(*) FROM tresor_exhibits) = 0, 'a locked out admin sees no exhibits';
  ASSERT (SELECT count(*) FROM tresor_find('Quastenflosser')) = 0, 'and finds none';
  BEGIN
    PERFORM tresor_fill_exhibits('[]');
    RAISE EXCEPTION 'fill must be refused';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
  BEGIN
    INSERT INTO tresor_exhibits (id, entry_id, part, title, source_url)
      VALUES ('q3', 'northwoods-original', 'kapitel', 'x', 'https://example.org');
    RAISE EXCEPTION 'insert must be refused';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
END $$;
RESET ROLE;
SET test.uid = '00000000-0000-0000-0000-0000000000f1';
SET ROLE authenticated;
DO $$ BEGIN
  ASSERT (SELECT count(*) FROM tresor_exhibits) = 2, 'the root admin reads them';
  ASSERT (SELECT id FROM tresor_find('Quastenflosser')) = 'northwoods-original', 'the search reaches the exhibits';
  ASSERT (SELECT snippet FROM tresor_find('Quastenflosser')) LIKE '%«Quastenflosser»%', 'with the words marked';
  ASSERT (SELECT count(*) FROM tresor_find('Kuba')) > 0, 'the files are still found';
END $$;
RESET ROLE;
DELETE FROM tresor_exhibits;
-- New files (v330 and v331): load twice, nothing doubles, every file has people and its full text.
\ir ../migrations/20261223_v330_tresor_neu_01.sql
\ir ../migrations/20261223_v331_tresor_neu_02.sql
CREATE TEMP TABLE neu_before AS SELECT (SELECT count(*) FROM tresor_entries) AS e, (SELECT count(*) FROM tresor_exhibits) AS x;
\ir ../migrations/20261223_v330_tresor_neu_01.sql
\ir ../migrations/20261223_v331_tresor_neu_02.sql
DO $$ BEGIN
  ASSERT (SELECT count(*) FROM tresor_entries) = (SELECT e FROM neu_before), 'new files: a repeated load adds no file';
  ASSERT (SELECT count(*) FROM tresor_exhibits) = (SELECT x FROM neu_before), 'new files: a repeated load adds no exhibit';
  ASSERT (SELECT count(*) FROM tresor_entries WHERE id IN ('bnd-journalisten', 'el-masri', 'lockheed-starfighter', 'masken-affaere', 'otto-john', 'pkw-maut', 'spiegel-affaere', 'traube-lauschangriff', 'visa-ausschuss')) = 9, 'all nine new files are there';
  ASSERT (SELECT count(*) FROM tresor_entries WHERE id IN ('bnd-journalisten', 'el-masri', 'lockheed-starfighter', 'masken-affaere', 'otto-john', 'pkw-maut', 'spiegel-affaere', 'traube-lauschangriff', 'visa-ausschuss') AND full_text = '') = 0, 'every new file has its full text';
  ASSERT (SELECT count(*) FROM tresor_entries e WHERE e.id IN ('bnd-journalisten', 'el-masri', 'lockheed-starfighter', 'masken-affaere', 'otto-john', 'pkw-maut', 'spiegel-affaere', 'traube-lauschangriff', 'visa-ausschuss')
          AND (SELECT count(*) FROM tresor_exhibits x WHERE x.entry_id = e.id) < 40) = 0, 'every new file has 40 exhibits';
  ASSERT (SELECT count(*) FROM tresor_entries e WHERE e.id IN ('bnd-journalisten', 'el-masri', 'lockheed-starfighter', 'masken-affaere', 'otto-john', 'pkw-maut', 'spiegel-affaere', 'traube-lauschangriff', 'visa-ausschuss')
          AND NOT EXISTS (SELECT 1 FROM tresor_entry_people p WHERE p.entry_id = e.id)) = 0, 'every new file names people';
END $$;
-- BEGIN tresor-neu packs (v332 and later): load twice, nothing doubles, every file complete.
\ir ../migrations/20261223_v332_tresor_neu_03.sql
\ir ../migrations/20261223_v333_tresor_neu_04.sql
\ir ../migrations/20261223_v334_tresor_neu_05.sql
\ir ../migrations/20261223_v335_tresor_neu_06.sql
\ir ../migrations/20261223_v336_tresor_neu_07.sql
\ir ../migrations/20261223_v337_tresor_neu_08.sql
\ir ../migrations/20261223_v338_tresor_neu_09.sql
\ir ../migrations/20261223_v339_tresor_neu_10.sql
\ir ../migrations/20261223_v340_tresor_neu_11.sql
\ir ../migrations/20261223_v341_tresor_neu_12.sql
\ir ../migrations/20261223_v342_tresor_neu_13.sql
\ir ../migrations/20261223_v343_tresor_neu_14.sql
\ir ../migrations/20261223_v344_tresor_neu_15.sql
\ir ../migrations/20261223_v345_tresor_neu_16.sql
\ir ../migrations/20261223_v346_tresor_neu_17.sql
\ir ../migrations/20261223_v347_tresor_neu_18.sql
\ir ../migrations/20261223_v348_tresor_neu_19.sql
\ir ../migrations/20261223_v349_tresor_neu_20.sql
\ir ../migrations/20261223_v370_tresor_neu_21.sql
\ir ../migrations/20261223_v371_tresor_neu_22.sql
\ir ../migrations/20261223_v372_tresor_neu_23.sql
\ir ../migrations/20261223_v373_tresor_neu_24.sql
\ir ../migrations/20261223_v374_tresor_neu_25.sql
CREATE TEMP TABLE neu2_before AS SELECT (SELECT count(*) FROM tresor_entries) AS e, (SELECT count(*) FROM tresor_exhibits) AS x;
\ir ../migrations/20261223_v332_tresor_neu_03.sql
\ir ../migrations/20261223_v333_tresor_neu_04.sql
\ir ../migrations/20261223_v334_tresor_neu_05.sql
\ir ../migrations/20261223_v335_tresor_neu_06.sql
\ir ../migrations/20261223_v336_tresor_neu_07.sql
\ir ../migrations/20261223_v337_tresor_neu_08.sql
\ir ../migrations/20261223_v338_tresor_neu_09.sql
\ir ../migrations/20261223_v339_tresor_neu_10.sql
\ir ../migrations/20261223_v340_tresor_neu_11.sql
\ir ../migrations/20261223_v341_tresor_neu_12.sql
\ir ../migrations/20261223_v342_tresor_neu_13.sql
\ir ../migrations/20261223_v343_tresor_neu_14.sql
\ir ../migrations/20261223_v344_tresor_neu_15.sql
\ir ../migrations/20261223_v345_tresor_neu_16.sql
\ir ../migrations/20261223_v346_tresor_neu_17.sql
\ir ../migrations/20261223_v347_tresor_neu_18.sql
\ir ../migrations/20261223_v348_tresor_neu_19.sql
\ir ../migrations/20261223_v349_tresor_neu_20.sql
\ir ../migrations/20261223_v370_tresor_neu_21.sql
\ir ../migrations/20261223_v371_tresor_neu_22.sql
\ir ../migrations/20261223_v372_tresor_neu_23.sql
\ir ../migrations/20261223_v373_tresor_neu_24.sql
\ir ../migrations/20261223_v374_tresor_neu_25.sql
DO $$ BEGIN
  ASSERT (SELECT count(*) FROM tresor_entries) = (SELECT e FROM neu2_before), 'packs: a repeated load adds no file';
  ASSERT (SELECT count(*) FROM tresor_exhibits) = (SELECT x FROM neu2_before), 'packs: a repeated load adds no exhibit';
  ASSERT (SELECT count(*) FROM tresor_entries WHERE id IN ('aserbaidschan-affaere', 'netzpolitik-landesverrat', 'olympia-1972', 'raf-ddr', 'ikb-sachsenlb', 'p26', 'tinner', 'cambridge-five', 'gordijewski', 'bnd-markus-r', 'mauerschuetzen', 'lkw-kartell', 'ibiza', 'stuxnet', 'ftx', 'worldcom', 'hildebrand-snb', 'bundestag-hack', 'volkszaehlung', 'vorratsdaten', 'eichmann-bnd', 'buwog', 'waldheim', 'tuna-bonds', 'parmalat', 'npd-verbot-vleute', 'harry-woerz', 'siemens-korruption', 'airbus-bestechung', 'strasser-lobby', 'ramelow-beobachtung', 'halle-anschlag', 'g36', 'schienenkartell', 'glencore', 'suisse-secrets', 'verdingkinder', 'vincenz-raiffeisen', 'sorge', 'topas', 'staatstrojaner', 'biermann', 'kentler', 'greensill', 'fifa-2015', 'pollard', 'profumo', 'vanunu', 'lockheed-1976', 'tiergartenmord', 'luebcke', 'landshut', 'wurstkartell', 'zementkartell', 'mirage-affaere', 'ajax-iran', 'lidl-ueberwachung', 'bad-kleinen', 'gladbeck', 'swissair', 'swissleaks', 'hanssen', 'kerviel', 'hanau', 'oury-jalloh', 'kirch-breuer', 'hypo-alpe-adria', 'opcw-gru', 'mincemeat', 'abu-ghraib', 'ivy-bells', 'lichtenhagen', 'solingen-1993', 'ddr-zwangsadoption', 'jeanmaire', 'loveparade', 'elbphilharmonie', 'aktion-t4', 'operation-infektion', 'lucona', 'akh-skandal', 'fichenaffaere', 'mitrochin', 'olympus', 'auschwitzprozess', 'heckler-mexiko', 'eurofighter', 'kaprun', 'kopp-affaere', 'archegos', 'telekom-spitzel', 'demjanjuk', 'ber-flughafen', 'schreiber-fuchs', 'ultra-bletchley', 'franz-fuchs', 'gorleben', 'haeftlingsfreikauf', 'schweizerhalle', 'heimkinder-west', 'bvt-razzia', 'forex-kartell', 'ddr-haeftlingsarbeit', 'torgau', 'hypo-real-estate', 'autokartell', 'bawag', 'ben-barka', 'mollath', 'flowtex', 'deutsche-bank-spiegelhandel', 'glykolwein', 'ames', 'berliner-tunnel', 'illegals-2010', 'daimler-fcpa', 'mannesmann', 'vw-betriebsrat', 'toll-collect', 'lillehammer', 'boeing-max', 'oil-for-food', 'teapot-dome', 'noricum', 'commerzialbank', 'ischgl', 'odebrecht', 'klimastiftung-mv', 'telekom-austria', 'credit-suisse', 'barings', 'abramoff', 'qatargate', 'wells-fargo', 'stanford-ponzi', 'onyx', 'asse', 'daschner')) = 138, 'packs: all new files are there';
  ASSERT (SELECT count(*) FROM tresor_entries WHERE id IN ('aserbaidschan-affaere', 'netzpolitik-landesverrat', 'olympia-1972', 'raf-ddr', 'ikb-sachsenlb', 'p26', 'tinner', 'cambridge-five', 'gordijewski', 'bnd-markus-r', 'mauerschuetzen', 'lkw-kartell', 'ibiza', 'stuxnet', 'ftx', 'worldcom', 'hildebrand-snb', 'bundestag-hack', 'volkszaehlung', 'vorratsdaten', 'eichmann-bnd', 'buwog', 'waldheim', 'tuna-bonds', 'parmalat', 'npd-verbot-vleute', 'harry-woerz', 'siemens-korruption', 'airbus-bestechung', 'strasser-lobby', 'ramelow-beobachtung', 'halle-anschlag', 'g36', 'schienenkartell', 'glencore', 'suisse-secrets', 'verdingkinder', 'vincenz-raiffeisen', 'sorge', 'topas', 'staatstrojaner', 'biermann', 'kentler', 'greensill', 'fifa-2015', 'pollard', 'profumo', 'vanunu', 'lockheed-1976', 'tiergartenmord', 'luebcke', 'landshut', 'wurstkartell', 'zementkartell', 'mirage-affaere', 'ajax-iran', 'lidl-ueberwachung', 'bad-kleinen', 'gladbeck', 'swissair', 'swissleaks', 'hanssen', 'kerviel', 'hanau', 'oury-jalloh', 'kirch-breuer', 'hypo-alpe-adria', 'opcw-gru', 'mincemeat', 'abu-ghraib', 'ivy-bells', 'lichtenhagen', 'solingen-1993', 'ddr-zwangsadoption', 'jeanmaire', 'loveparade', 'elbphilharmonie', 'aktion-t4', 'operation-infektion', 'lucona', 'akh-skandal', 'fichenaffaere', 'mitrochin', 'olympus', 'auschwitzprozess', 'heckler-mexiko', 'eurofighter', 'kaprun', 'kopp-affaere', 'archegos', 'telekom-spitzel', 'demjanjuk', 'ber-flughafen', 'schreiber-fuchs', 'ultra-bletchley', 'franz-fuchs', 'gorleben', 'haeftlingsfreikauf', 'schweizerhalle', 'heimkinder-west', 'bvt-razzia', 'forex-kartell', 'ddr-haeftlingsarbeit', 'torgau', 'hypo-real-estate', 'autokartell', 'bawag', 'ben-barka', 'mollath', 'flowtex', 'deutsche-bank-spiegelhandel', 'glykolwein', 'ames', 'berliner-tunnel', 'illegals-2010', 'daimler-fcpa', 'mannesmann', 'vw-betriebsrat', 'toll-collect', 'lillehammer', 'boeing-max', 'oil-for-food', 'teapot-dome', 'noricum', 'commerzialbank', 'ischgl', 'odebrecht', 'klimastiftung-mv', 'telekom-austria', 'credit-suisse', 'barings', 'abramoff', 'qatargate', 'wells-fargo', 'stanford-ponzi', 'onyx', 'asse', 'daschner') AND full_text = '') = 0, 'packs: every file has its full text';
  ASSERT (SELECT count(*) FROM tresor_entries e WHERE e.id IN ('aserbaidschan-affaere', 'netzpolitik-landesverrat', 'olympia-1972', 'raf-ddr', 'ikb-sachsenlb', 'p26', 'tinner', 'cambridge-five', 'gordijewski', 'bnd-markus-r', 'mauerschuetzen', 'lkw-kartell', 'ibiza', 'stuxnet', 'ftx', 'worldcom', 'hildebrand-snb', 'bundestag-hack', 'volkszaehlung', 'vorratsdaten', 'eichmann-bnd', 'buwog', 'waldheim', 'tuna-bonds', 'parmalat', 'npd-verbot-vleute', 'harry-woerz', 'siemens-korruption', 'airbus-bestechung', 'strasser-lobby', 'ramelow-beobachtung', 'halle-anschlag', 'g36', 'schienenkartell', 'glencore', 'suisse-secrets', 'verdingkinder', 'vincenz-raiffeisen', 'sorge', 'topas', 'staatstrojaner', 'biermann', 'kentler', 'greensill', 'fifa-2015', 'pollard', 'profumo', 'vanunu', 'lockheed-1976', 'tiergartenmord', 'luebcke', 'landshut', 'wurstkartell', 'zementkartell', 'mirage-affaere', 'ajax-iran', 'lidl-ueberwachung', 'bad-kleinen', 'gladbeck', 'swissair', 'swissleaks', 'hanssen', 'kerviel', 'hanau', 'oury-jalloh', 'kirch-breuer', 'hypo-alpe-adria', 'opcw-gru', 'mincemeat', 'abu-ghraib', 'ivy-bells', 'lichtenhagen', 'solingen-1993', 'ddr-zwangsadoption', 'jeanmaire', 'loveparade', 'elbphilharmonie', 'aktion-t4', 'operation-infektion', 'lucona', 'akh-skandal', 'fichenaffaere', 'mitrochin', 'olympus', 'auschwitzprozess', 'heckler-mexiko', 'eurofighter', 'kaprun', 'kopp-affaere', 'archegos', 'telekom-spitzel', 'demjanjuk', 'ber-flughafen', 'schreiber-fuchs', 'ultra-bletchley', 'franz-fuchs', 'gorleben', 'haeftlingsfreikauf', 'schweizerhalle', 'heimkinder-west', 'bvt-razzia', 'forex-kartell', 'ddr-haeftlingsarbeit', 'torgau', 'hypo-real-estate', 'autokartell', 'bawag', 'ben-barka', 'mollath', 'flowtex', 'deutsche-bank-spiegelhandel', 'glykolwein', 'ames', 'berliner-tunnel', 'illegals-2010', 'daimler-fcpa', 'mannesmann', 'vw-betriebsrat', 'toll-collect', 'lillehammer', 'boeing-max', 'oil-for-food', 'teapot-dome', 'noricum', 'commerzialbank', 'ischgl', 'odebrecht', 'klimastiftung-mv', 'telekom-austria', 'credit-suisse', 'barings', 'abramoff', 'qatargate', 'wells-fargo', 'stanford-ponzi', 'onyx', 'asse', 'daschner')
          AND (SELECT count(*) FROM tresor_exhibits x WHERE x.entry_id = e.id) < 40) = 0, 'packs: every file has 40 exhibits';
  ASSERT (SELECT count(*) FROM tresor_entries e WHERE e.id IN ('aserbaidschan-affaere', 'netzpolitik-landesverrat', 'olympia-1972', 'raf-ddr', 'ikb-sachsenlb', 'p26', 'tinner', 'cambridge-five', 'gordijewski', 'bnd-markus-r', 'mauerschuetzen', 'lkw-kartell', 'ibiza', 'stuxnet', 'ftx', 'worldcom', 'hildebrand-snb', 'bundestag-hack', 'volkszaehlung', 'vorratsdaten', 'eichmann-bnd', 'buwog', 'waldheim', 'tuna-bonds', 'parmalat', 'npd-verbot-vleute', 'harry-woerz', 'siemens-korruption', 'airbus-bestechung', 'strasser-lobby', 'ramelow-beobachtung', 'halle-anschlag', 'g36', 'schienenkartell', 'glencore', 'suisse-secrets', 'verdingkinder', 'vincenz-raiffeisen', 'sorge', 'topas', 'staatstrojaner', 'biermann', 'kentler', 'greensill', 'fifa-2015', 'pollard', 'profumo', 'vanunu', 'lockheed-1976', 'tiergartenmord', 'luebcke', 'landshut', 'wurstkartell', 'zementkartell', 'mirage-affaere', 'ajax-iran', 'lidl-ueberwachung', 'bad-kleinen', 'gladbeck', 'swissair', 'swissleaks', 'hanssen', 'kerviel', 'hanau', 'oury-jalloh', 'kirch-breuer', 'hypo-alpe-adria', 'opcw-gru', 'mincemeat', 'abu-ghraib', 'ivy-bells', 'lichtenhagen', 'solingen-1993', 'ddr-zwangsadoption', 'jeanmaire', 'loveparade', 'elbphilharmonie', 'aktion-t4', 'operation-infektion', 'lucona', 'akh-skandal', 'fichenaffaere', 'mitrochin', 'olympus', 'auschwitzprozess', 'heckler-mexiko', 'eurofighter', 'kaprun', 'kopp-affaere', 'archegos', 'telekom-spitzel', 'demjanjuk', 'ber-flughafen', 'schreiber-fuchs', 'ultra-bletchley', 'franz-fuchs', 'gorleben', 'haeftlingsfreikauf', 'schweizerhalle', 'heimkinder-west', 'bvt-razzia', 'forex-kartell', 'ddr-haeftlingsarbeit', 'torgau', 'hypo-real-estate', 'autokartell', 'bawag', 'ben-barka', 'mollath', 'flowtex', 'deutsche-bank-spiegelhandel', 'glykolwein', 'ames', 'berliner-tunnel', 'illegals-2010', 'daimler-fcpa', 'mannesmann', 'vw-betriebsrat', 'toll-collect', 'lillehammer', 'boeing-max', 'oil-for-food', 'teapot-dome', 'noricum', 'commerzialbank', 'ischgl', 'odebrecht', 'klimastiftung-mv', 'telekom-austria', 'credit-suisse', 'barings', 'abramoff', 'qatargate', 'wells-fargo', 'stanford-ponzi', 'onyx', 'asse', 'daschner')
          AND NOT EXISTS (SELECT 1 FROM tresor_entry_people p WHERE p.entry_id = e.id)) = 0, 'packs: every file names people';
END $$;
-- END tresor-neu packs
SELECT 'tresor ok';
