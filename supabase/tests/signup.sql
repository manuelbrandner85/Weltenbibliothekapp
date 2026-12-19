-- Laeuft in GitHub Actions gegen eine leere Test-Datenbank.
\set ON_ERROR_STOP on
CREATE SCHEMA auth;
CREATE TABLE auth.users (id uuid PRIMARY KEY, email text, raw_user_meta_data jsonb);
CREATE FUNCTION auth.role() RETURNS text LANGUAGE sql STABLE AS
  $$ SELECT NULLIF(current_setting('request.jwt.claim.role', true), '') $$;
CREATE TABLE public.profiles (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(), username text UNIQUE,
  display_name text, role text NOT NULL DEFAULT 'user', world text);
\ir ../migrations/20260517_v71_admin_role_trigger.sql
\ir ../migrations/20261207_v143_signup_profile.sql
\ir ../migrations/20260517_v71_admin_role_trigger.sql
\ir ../migrations/20261207_v143_signup_profile.sql

INSERT INTO public.profiles (username) VALUES ('Weltenbibliothek');
-- Geraete ohne E-Mail, gleicher Name zweimal, vergebener Name
INSERT INTO auth.users VALUES
  ('00000000-0000-0000-0000-0000000000a1', NULL, '{}'),
  ('00000000-0000-0000-0000-0000000000a2', NULL, NULL),
  ('00000000-0000-0000-0000-0000000000a3', 'anna@example.org', '{}'),
  ('00000000-0000-0000-0000-0000000000a4', 'anna@example.com', '{}'),
  ('00000000-0000-0000-0000-0000000000a5', NULL, '{"username":"WELTENBIBLIOTHEK"}');
DO $$ BEGIN
  ASSERT (SELECT count(*) FROM profiles) = 6, 'jede Anmeldung hat ein Profil';
  ASSERT (SELECT count(*) FROM profiles WHERE role <> 'user') = 1, 'nur ein Hauptkonto';
  ASSERT (SELECT username FROM profiles WHERE id = '00000000-0000-0000-0000-0000000000a3') = 'anna', 'Name aus E-Mail';
END $$;

-- Pflichtfeld oder fehlende Tabelle: Anmeldung klappt trotzdem
UPDATE profiles SET username = id::text WHERE username IS NULL;
ALTER TABLE profiles ALTER COLUMN username SET NOT NULL;
INSERT INTO auth.users VALUES ('00000000-0000-0000-0000-0000000000b1', NULL, '{}');
DO $$ BEGIN
  ASSERT (SELECT username FROM profiles WHERE id = '00000000-0000-0000-0000-0000000000b1') LIKE 'user_%', 'Ersatzname';
END $$;

-- Eigener Name ersetzt den Ersatznamen, danach ist er fest
CREATE FUNCTION auth.uid() RETURNS uuid LANGUAGE sql STABLE AS $$ SELECT NULL::uuid $$;
CREATE TABLE public.username_change_requests (
  profile_id uuid, requested_username text, status text, decided_at timestamptz);
\ir ../migrations/20261208_v147_replace_automatic_name.sql
CREATE TRIGGER profiles_username_immutable BEFORE UPDATE OF username ON public.profiles
  FOR EACH ROW EXECUTE FUNCTION public.enforce_username_immutability();
UPDATE profiles SET username = 'clara' WHERE id = '00000000-0000-0000-0000-0000000000b1';
DO $$ BEGIN
  ASSERT (SELECT username FROM profiles WHERE id = '00000000-0000-0000-0000-0000000000b1') = 'clara', 'eigener Name';
  BEGIN
    UPDATE profiles SET username = 'dora' WHERE username = 'clara';
    RAISE EXCEPTION 'Name war aenderbar' USING ERRCODE = 'XX000';
  EXCEPTION WHEN raise_exception THEN NULL;
  END;
END $$;

-- Aufrufe aus der App
SET request.jwt.claim.role = 'authenticated';
INSERT INTO profiles (username, role) VALUES ('ben', 'admin');
UPDATE profiles SET role = 'root_admin' WHERE username = 'anna';
UPDATE profiles SET display_name = 'x' WHERE username = 'Weltenbibliothek';
DO $$ BEGIN
  ASSERT (SELECT count(*) FROM profiles WHERE role <> 'user') = 1, 'Rolle bleibt';
  BEGIN
    INSERT INTO profiles (username) VALUES ('weltenBibliothek');
    RAISE EXCEPTION 'Hauptname war frei';
  EXCEPTION WHEN unique_violation THEN NULL;
  END;
END $$;

-- Server vergibt Rollen weiterhin
SET request.jwt.claim.role = 'service_role';
UPDATE profiles SET role = 'moderator' WHERE username = 'ben';
INSERT INTO profiles (username) VALUES ('WeltenBIBLIOTHEK');
DO $$ BEGIN
  ASSERT (SELECT role FROM profiles WHERE username = 'ben') = 'moderator', 'Server setzt Rolle';
  ASSERT (SELECT role FROM profiles WHERE username = 'Weltenbibliothek') = 'root_admin', 'Hauptkonto bleibt';
  ASSERT (SELECT count(*) FROM profiles WHERE role = 'root_admin') = 1, 'nur ein Hauptkonto';
END $$;

RESET request.jwt.claim.role;
ALTER TABLE profiles RENAME TO profiles_weg;
INSERT INTO auth.users VALUES ('00000000-0000-0000-0000-0000000000b2', NULL, '{}');
SELECT 'ok';
