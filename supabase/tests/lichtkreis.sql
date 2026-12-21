-- Laeuft in GitHub Actions gegen eine leere Test-Datenbank.
\set ON_ERROR_STOP on
DO $$ BEGIN CREATE ROLE anon; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE ROLE authenticated; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN CREATE ROLE service_role; EXCEPTION WHEN duplicate_object THEN NULL; END $$;
ALTER ROLE service_role BYPASSRLS;
CREATE SCHEMA auth;
GRANT USAGE ON SCHEMA auth TO authenticated;
CREATE TABLE auth.users (id uuid PRIMARY KEY);
CREATE FUNCTION auth.uid() RETURNS uuid LANGUAGE sql STABLE AS
  $$ SELECT NULLIF(current_setting('test.uid', true), '')::uuid $$;
CREATE TABLE public.profiles (id uuid PRIMARY KEY, username text, role text);
CREATE TABLE public.user_blocks (blocker uuid, blocked uuid);
CREATE TABLE public.reported_messages (id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  message_id text NOT NULL, room_id text, reporter_id text NOT NULL, reporter_name text, target_user text,
  author_id text, reason text NOT NULL, notes text, world text, content_snapshot text,
  message_created_at timestamptz, status text NOT NULL DEFAULT 'open', created_at timestamptz NOT NULL DEFAULT now());
CREATE FUNCTION public.member_blocked(member uuid, live boolean) RETURNS boolean
  LANGUAGE sql AS $$ SELECT member::text LIKE '%c3' $$;
CREATE FUNCTION public.person_profile(p uuid) RETURNS uuid LANGUAGE sql AS $$ SELECT p $$;
CREATE FUNCTION public.my_profile_id() RETURNS uuid LANGUAGE sql STABLE AS $$ SELECT auth.uid() $$;
CREATE FUNCTION public.has_blocked(p_owner uuid, p_other uuid) RETURNS boolean LANGUAGE sql AS
  $$ SELECT EXISTS (SELECT 1 FROM public.user_blocks b WHERE b.blocker = p_owner AND b.blocked = p_other) $$;
CREATE FUNCTION public.chat_may_moderate(p_author text) RETURNS boolean LANGUAGE sql SECURITY DEFINER AS
  $$ SELECT EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'moderator') $$;
CREATE FUNCTION public.keep_area_closed() RETURNS trigger LANGUAGE plpgsql AS $$ BEGIN RETURN NEW; END $$;
CREATE PUBLICATION supabase_realtime;
\ir ../migrations/20261222_v281_lichtkreis.sql
\ir ../migrations/20261222_v281_lichtkreis.sql
INSERT INTO auth.users SELECT ('00000000-0000-0000-0000-0000000000' || x)::uuid
  FROM unnest(ARRAY['a1', 'b2', 'c3', 'd4', 'e5']) x;
INSERT INTO profiles SELECT id, CASE WHEN id::text LIKE '%e5' THEN 'user_e5' ELSE 'name' || right(id::text, 2) END,
  CASE WHEN id::text LIKE '%d4' THEN 'moderator' ELSE 'user' END FROM auth.users;

SET ROLE authenticated;
SET test.uid = '00000000-0000-0000-0000-0000000000a1';
INSERT INTO lichtkreis_lichter (fuer, gruss, ort) VALUES ('  Oma   Lisa ', 'Ich denke an dich.', 'DE-BY');
INSERT INTO lichtkreis_lichter (fuer, ort, mit_name) VALUES ('Frieden', 'AT', true);
DO $$ BEGIN
  ASSERT (SELECT string_agg(fuer || ':' || name, ',' ORDER BY fuer) FROM lichtkreis_lichter)
    = 'Frieden:namea1,Oma Lisa:', 'Name nur auf Wunsch, Text aufgeraeumt';
  ASSERT (SELECT bool_and(expires_at BETWEEN now() + interval '6 days 23 hours' AND now() + interval '7 days 1 hour')
    FROM lichtkreis_lichter), 'sieben Tage';
  BEGIN PERFORM user_id FROM lichtkreis_lichter; RAISE EXCEPTION 'Kennung lesbar';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
  BEGIN INSERT INTO lichtkreis_lichter (fuer, ort, expires_at) VALUES ('Ewig', 'DE', now() + interval '9 years');
    RAISE EXCEPTION 'Ablauf frei waehlbar';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
  BEGIN INSERT INTO lichtkreis_lichter (fuer, gruss, ort) VALUES ('Werbung', 'www.beispiel.de', 'DE');
    RAISE EXCEPTION 'Link erlaubt';
  EXCEPTION WHEN invalid_parameter_value THEN NULL; END;
  BEGIN INSERT INTO lichtkreis_lichter (fuer, ort) VALUES ('Genau', '48.1,11.5');
    RAISE EXCEPTION 'genauer Ort erlaubt';
  EXCEPTION WHEN check_violation THEN NULL; END;
  BEGIN INSERT INTO lichtkreis_lichter (fuer, gruss, ort) VALUES ('Lang', repeat('x', 281), 'DE');
    RAISE EXCEPTION 'zu lang erlaubt';
  EXCEPTION WHEN check_violation THEN NULL; END;
END $$;
INSERT INTO lichtkreis_lichter (fuer, ort) VALUES ('Drittes', 'CH');
DO $$ BEGIN
  INSERT INTO lichtkreis_lichter (fuer, ort) VALUES ('Viertes', 'CH');
  RAISE EXCEPTION 'vier an einem Tag';
EXCEPTION WHEN program_limit_exceeded THEN NULL; END $$;
-- Taking one away gives no new one for today, and the counter stays closed.
DO $$ BEGIN
  DELETE FROM lichtkreis_lichter WHERE fuer = 'Drittes';
  INSERT INTO lichtkreis_lichter (fuer, ort) VALUES ('Viertes', 'CH');
  RAISE EXCEPTION 'Limit durch Loeschen umgangen';
EXCEPTION WHEN program_limit_exceeded THEN NULL; END $$;
DO $$ BEGIN DELETE FROM lichtkreis_zaehler; RAISE EXCEPTION 'Zaehler offen';
EXCEPTION WHEN insufficient_privilege THEN NULL; END $$;

-- A second person lights along once, cannot remove, can report.
SET test.uid = '00000000-0000-0000-0000-0000000000b2';
INSERT INTO lichtkreis_mit (licht_id) SELECT id FROM lichtkreis_lichter WHERE fuer = 'Oma Lisa';
DO $$ DECLARE l jsonb := lichtkreis_liste(); BEGIN
  ASSERT (l->>'konto')::boolean AND jsonb_array_length(l->'lichter') = 3, 'drei Lichter';
  ASSERT (SELECT (x->>'mit')::int = 1 AND (x->>'dabei')::boolean AND NOT (x->>'mein')::boolean
      AND NOT (x->>'entfernbar')::boolean AND NOT x ? 'user_id'
    FROM jsonb_array_elements(l->'lichter') x WHERE x->>'fuer' = 'Oma Lisa'), 'mitgeleuchtet';
  BEGIN
    INSERT INTO lichtkreis_mit (licht_id) SELECT id FROM lichtkreis_lichter WHERE fuer = 'Oma Lisa';
    RAISE EXCEPTION 'zweimal mitgeleuchtet';
  EXCEPTION WHEN unique_violation THEN NULL; END;
END $$;
DELETE FROM lichtkreis_lichter WHERE fuer = 'Frieden';
DO $$ BEGIN ASSERT (SELECT count(*) FROM lichtkreis_lichter) = 3, 'fremde Lichter bleiben'; END $$;
SELECT lichtkreis_melden((SELECT id FROM lichtkreis_lichter WHERE fuer = 'Drittes'), 'spam', '');
SELECT lichtkreis_melden((SELECT id FROM lichtkreis_lichter WHERE fuer = 'Drittes'), 'spam', '');
DO $$ BEGIN
  ASSERT jsonb_array_length(lichtkreis_liste()->'lichter') = 2, 'Gemeldetes ist fuer mich weg';
END $$;

-- Restricted person and guest: look, but do not light.
SET test.uid = '00000000-0000-0000-0000-0000000000c3';
DO $$ BEGIN
  INSERT INTO lichtkreis_lichter (fuer, ort) VALUES ('Gesperrt', 'DE');
  RAISE EXCEPTION 'gesperrt und trotzdem angezuendet';
EXCEPTION WHEN insufficient_privilege THEN NULL; END $$;
SET test.uid = '00000000-0000-0000-0000-0000000000e5';
DO $$ DECLARE l jsonb := lichtkreis_liste(); BEGIN
  ASSERT NOT (l->>'konto')::boolean AND jsonb_array_length(l->'lichter') = 3, 'Gast sieht alles';
  INSERT INTO lichtkreis_lichter (fuer, ort) VALUES ('Gast', 'DE');
  RAISE EXCEPTION 'Gast hat angezuendet';
EXCEPTION WHEN invalid_authorization_specification THEN NULL; END $$;

-- A block hides lights with a name for the one who blocks; the other side notices nothing.
RESET ROLE;
INSERT INTO user_blocks VALUES ('00000000-0000-0000-0000-0000000000b2', '00000000-0000-0000-0000-0000000000a1');
DO $$ BEGIN
  ASSERT (SELECT count(*) FROM reported_messages WHERE room_id = 'Lichtkreis'
    AND content_snapshot = 'Licht für: Drittes' AND target_user = 'namea1') = 1, 'eine Meldung';
END $$;
SET ROLE authenticated;
SET test.uid = '00000000-0000-0000-0000-0000000000b2';
DO $$ BEGIN
  ASSERT (SELECT string_agg(x->>'fuer', ',') FROM jsonb_array_elements(lichtkreis_liste()->'lichter') x)
    = 'Oma Lisa', 'mit Namen weg, namenlos verraet nichts';
  ASSERT (SELECT string_agg(fuer, ',' ORDER BY fuer) FROM lichtkreis_lichter)
    = 'Drittes,Oma Lisa', 'auch direkt';
END $$;
SET test.uid = '00000000-0000-0000-0000-0000000000a1';
DO $$ BEGIN ASSERT jsonb_array_length(lichtkreis_liste()->'lichter') = 3, 'merkt nichts'; END $$;

-- The team removes, the author too; what has burnt down is gone for all.
SET test.uid = '00000000-0000-0000-0000-0000000000d4';
DELETE FROM lichtkreis_lichter WHERE fuer = 'Drittes';
SET test.uid = '00000000-0000-0000-0000-0000000000a1';
DELETE FROM lichtkreis_lichter WHERE fuer = 'Frieden';
DO $$ BEGIN ASSERT (SELECT count(*) FROM lichtkreis_lichter) = 1, 'zwei entfernt'; END $$;
RESET ROLE;
UPDATE lichtkreis_lichter SET expires_at = now() - interval '1 minute';
SET ROLE authenticated;
DO $$ BEGIN
  ASSERT jsonb_array_length(lichtkreis_liste()->'lichter') = 0, 'abgebrannt';
  ASSERT (SELECT count(*) FROM lichtkreis_lichter) = 0, 'abgebrannt, direkt';
END $$;
SET ROLE anon;
DO $$ BEGIN PERFORM id FROM lichtkreis_lichter; RAISE EXCEPTION 'ohne Anmeldung lesbar';
EXCEPTION WHEN insufficient_privilege THEN NULL; END $$;
