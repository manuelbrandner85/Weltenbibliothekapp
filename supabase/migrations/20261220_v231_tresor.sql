-- v231: Tresor. A vault of released documents, analyses, recordings and
-- archives across all four worlds. Only the root admin and the people he
-- unlocks one by one may read it; only the root admin may change it.
-- Idempotent, runs again on every push.
--
--  1. Tables: unlocked people, entries, people in the files, their links.
--  2. Who may read, who may write (RLS).
--  3. Functions for the app: status, unlock, lock again, list.
--  4. The entries themselves.

-- ── 1. Tables ─────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.tresor_access (
  user_id    uuid PRIMARY KEY REFERENCES public.profiles(id) ON DELETE CASCADE,
  granted_by uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.tresor_entries (
  id          text PRIMARY KEY,
  world       text NOT NULL CHECK (world IN ('materie', 'energie', 'vorhang', 'ursprung')),
  section     text NOT NULL,
  kind        text NOT NULL CHECK (kind IN ('dokument', 'analyse', 'video', 'ton', 'bild', 'nachricht', 'buch', 'archiv')),
  title       text NOT NULL,
  summary     text NOT NULL DEFAULT '',
  analysis    text NOT NULL DEFAULT '',
  counter     text NOT NULL DEFAULT '',
  framing     text NOT NULL DEFAULT '',
  excerpt     text NOT NULL DEFAULT '',
  lang        text NOT NULL DEFAULT 'en',
  url         text NOT NULL CHECK (url ~ '^https://'),
  origin      text NOT NULL DEFAULT '',
  date_from   date,
  date_to     date,
  date_text   text NOT NULL DEFAULT '',
  place_name  text,
  place_lat   double precision CHECK (place_lat BETWEEN -90 AND 90),
  place_lng   double precision CHECK (place_lng BETWEEN -180 AND 180),
  evidence    text NOT NULL DEFAULT 'belegt' CHECK (evidence IN ('belegt', 'umstritten', 'widerlegt')),
  sources     jsonb NOT NULL DEFAULT '[]'::jsonb,
  versions    jsonb NOT NULL DEFAULT '[]'::jsonb,
  transcript  jsonb NOT NULL DEFAULT '[]'::jsonb,
  full_text   text NOT NULL DEFAULT '',
  sort        integer NOT NULL DEFAULT 0,
  updated_at  timestamptz NOT NULL DEFAULT now()
);
ALTER TABLE public.tresor_entries ADD COLUMN IF NOT EXISTS search tsvector
  GENERATED ALWAYS AS (to_tsvector('german',
    coalesce(title, '') || ' ' || coalesce(summary, '') || ' ' || coalesce(analysis, '') || ' ' ||
    coalesce(counter, '') || ' ' || coalesce(section, '') || ' ' || coalesce(full_text, ''))) STORED;
CREATE INDEX IF NOT EXISTS tresor_entries_search_idx ON public.tresor_entries USING gin (search);
CREATE INDEX IF NOT EXISTS tresor_entries_world_idx ON public.tresor_entries (world, section, sort);

CREATE TABLE IF NOT EXISTS public.tresor_people (
  id      text PRIMARY KEY,
  name    text NOT NULL,
  kind    text NOT NULL DEFAULT 'person' CHECK (kind IN ('person', 'organisation')),
  role    text NOT NULL DEFAULT '',
  summary text NOT NULL DEFAULT ''
);

CREATE TABLE IF NOT EXISTS public.tresor_entry_people (
  entry_id  text NOT NULL REFERENCES public.tresor_entries(id) ON DELETE CASCADE,
  person_id text NOT NULL REFERENCES public.tresor_people(id) ON DELETE CASCADE,
  role      text NOT NULL DEFAULT '',
  PRIMARY KEY (entry_id, person_id)
);

-- A link between two people needs a proof.
CREATE TABLE IF NOT EXISTS public.tresor_links (
  from_id      text NOT NULL REFERENCES public.tresor_people(id) ON DELETE CASCADE,
  to_id        text NOT NULL REFERENCES public.tresor_people(id) ON DELETE CASCADE,
  kind         text NOT NULL,
  evidence     text NOT NULL,
  evidence_url text NOT NULL CHECK (evidence_url ~ '^https://'),
  PRIMARY KEY (from_id, to_id, kind)
);

-- ── 2. Who may read, who may write ────────────────────────────────────────
CREATE OR REPLACE FUNCTION public.tresor_is_root() RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT EXISTS (SELECT 1 FROM public.profiles p
                 WHERE p.id = public.my_profile_id() AND p.role = 'root_admin')
$$;

CREATE OR REPLACE FUNCTION public.tresor_allowed() RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT public.tresor_is_root() OR EXISTS (
    SELECT 1 FROM public.tresor_access a WHERE a.user_id = public.my_profile_id())
$$;

REVOKE ALL ON FUNCTION public.tresor_is_root() FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.tresor_allowed() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.tresor_is_root() TO authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.tresor_allowed() TO authenticated, service_role;

DO $$
DECLARE t text; r record;
BEGIN
  FOREACH t IN ARRAY ARRAY['tresor_access', 'tresor_entries', 'tresor_people',
                           'tresor_entry_people', 'tresor_links'] LOOP
    EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY', t);
    FOR r IN SELECT policyname FROM pg_policies WHERE schemaname = 'public' AND tablename = t LOOP
      EXECUTE format('DROP POLICY %I ON public.%I', r.policyname, t);
    END LOOP;
    EXECUTE format('REVOKE ALL ON public.%I FROM anon', t);
    EXECUTE format('GRANT ALL ON public.%I TO service_role', t);
    EXECUTE format('GRANT SELECT, INSERT, UPDATE, DELETE ON public.%I TO authenticated', t);
    EXECUTE format('CREATE POLICY tresor_write ON public.%I FOR ALL TO authenticated '
                   'USING (public.tresor_is_root()) WITH CHECK (public.tresor_is_root())', t);
    IF t = 'tresor_access' THEN
      EXECUTE format('CREATE POLICY tresor_read ON public.%I FOR SELECT TO authenticated '
                     'USING (public.tresor_is_root() OR user_id = public.my_profile_id())', t);
    ELSE
      EXECUTE format('CREATE POLICY tresor_read ON public.%I FOR SELECT TO authenticated '
                     'USING (public.tresor_allowed())', t);
    END IF;
  END LOOP;
END $$;

-- ── 3. Functions for the app ──────────────────────────────────────────────
CREATE OR REPLACE FUNCTION public.tresor_status() RETURNS jsonb
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT jsonb_build_object('allowed', public.tresor_allowed(), 'root', public.tresor_is_root())
$$;

-- Unlocks one profile, chosen by its id from the search list.
CREATE OR REPLACE FUNCTION public.tresor_grant_user(p_user uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE v_role text; v_found boolean;
BEGIN
  IF NOT public.tresor_is_root() THEN
    RETURN jsonb_build_object('error', 'Nur der Hauptadmin kann den Tresor freischalten.');
  END IF;
  SELECT true, p.role INTO v_found, v_role FROM public.profiles p WHERE p.id = p_user;
  IF v_found IS NOT TRUE THEN
    RETURN jsonb_build_object('error', 'Dieses Profil gibt es nicht mehr.');
  END IF;
  IF v_role = 'root_admin' THEN
    RETURN jsonb_build_object('error', 'Der Hauptadmin sieht den Tresor ohnehin.');
  END IF;
  INSERT INTO public.tresor_access (user_id, granted_by)
  VALUES (p_user, public.my_profile_id())
  ON CONFLICT (user_id) DO NOTHING;
  RETURN jsonb_build_object('ok', true);
END $$;

-- Unlock by name: the exact name first; without it the name in any case,
-- but only when exactly one profile has it.
CREATE OR REPLACE FUNCTION public.tresor_grant(p_username text) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE v_name text := btrim(COALESCE(p_username, '')); v_ids uuid[];
BEGIN
  IF NOT public.tresor_is_root() THEN
    RETURN jsonb_build_object('error', 'Nur der Hauptadmin kann den Tresor freischalten.');
  END IF;
  SELECT array_agg(p.id) INTO v_ids FROM public.profiles p WHERE p.username = v_name;
  IF v_ids IS NULL THEN
    SELECT array_agg(p.id) INTO v_ids FROM public.profiles p WHERE lower(p.username) = lower(v_name);
  END IF;
  IF v_ids IS NULL THEN
    RETURN jsonb_build_object('error', 'Diesen Benutzernamen gibt es nicht.');
  END IF;
  IF cardinality(v_ids) > 1 THEN
    RETURN jsonb_build_object('error', 'Mehrere Profile heißen so. Bitte die Person in der Liste antippen.');
  END IF;
  RETURN public.tresor_grant_user(v_ids[1]);
END $$;

-- Profiles whose name or display name contains the search, for the list.
CREATE OR REPLACE FUNCTION public.tresor_search(p_query text)
RETURNS TABLE (user_id uuid, username text, display_name text, role text, unlocked boolean)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT p.id, p.username, p.display_name, p.role,
         EXISTS (SELECT 1 FROM public.tresor_access a WHERE a.user_id = p.id)
  FROM public.profiles p
  WHERE public.tresor_is_root()
    AND length(btrim(COALESCE(p_query, ''))) >= 2
    AND (strpos(lower(COALESCE(p.username, '')), lower(btrim(p_query))) > 0
      OR strpos(lower(COALESCE(p.display_name, '')), lower(btrim(p_query))) > 0)
  ORDER BY (lower(p.username) = lower(btrim(p_query))) IS TRUE DESC, p.username
  LIMIT 20
$$;

CREATE OR REPLACE FUNCTION public.tresor_revoke(p_user uuid) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
BEGIN
  IF NOT public.tresor_is_root() THEN
    RETURN jsonb_build_object('error', 'Nur der Hauptadmin kann den Tresor sperren.');
  END IF;
  DELETE FROM public.tresor_access WHERE user_id = p_user;
  RETURN jsonb_build_object('ok', true);
END $$;

CREATE OR REPLACE FUNCTION public.tresor_access_list()
RETURNS TABLE (user_id uuid, username text, display_name text, created_at timestamptz)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT a.user_id, p.username, p.display_name, a.created_at
  FROM public.tresor_access a JOIN public.profiles p ON p.id = a.user_id
  WHERE public.tresor_is_root()
  ORDER BY a.created_at DESC
$$;

REVOKE ALL ON FUNCTION public.tresor_status() FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.tresor_grant(text) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.tresor_grant_user(uuid) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.tresor_search(text) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.tresor_revoke(uuid) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.tresor_access_list() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.tresor_status() TO authenticated;
GRANT EXECUTE ON FUNCTION public.tresor_grant(text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.tresor_grant_user(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.tresor_search(text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.tresor_revoke(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION public.tresor_access_list() TO authenticated;

-- ── 4. The entries ────────────────────────────────────────────────────────
INSERT INTO public.tresor_people (id, name, kind, role, summary) VALUES
  ('epstein', 'Jeffrey Epstein', 'person', 'Finanzier, verurteilter Sexualstraftäter', 'Starb im August 2019 in Untersuchungshaft in New York.'),
  ('maxwell', 'Ghislaine Maxwell', 'person', 'Vertraute Epsteins, verurteilt', '2021 schuldig gesprochen, 2022 zu 20 Jahren Haft verurteilt.'),
  ('acosta', 'Alexander Acosta', 'person', 'US-Staatsanwalt in Südflorida 2005 bis 2009', 'Handelte 2007 das Nichtverfolgungsabkommen aus, später Arbeitsminister.'),
  ('staley', 'Jes Staley', 'person', 'früherer Manager von JPMorgan', 'Betreute Epstein als Kunden, später Chef von Barclays.'),
  ('jpmorgan', 'JPMorgan Chase', 'organisation', 'Bank', 'Führte Epsteins Konten von 1998 bis 2013.'),
  ('lemnitzer', 'Lyman Lemnitzer', 'person', 'Vorsitzender der US-Stabschefs 1960 bis 1962', 'Unterschrieb die Vorlage zur Operation Northwoods.'),
  ('hoover', 'J. Edgar Hoover', 'person', 'Direktor des FBI 1924 bis 1972', 'Unter ihm lief COINTELPRO.'),
  ('gottlieb', 'Sidney Gottlieb', 'person', 'Chemiker der CIA', 'Leitete die Versuche von MKUltra.'),
  ('helms', 'Richard Helms', 'person', 'Direktor der CIA 1966 bis 1973', 'Ließ 1973 einen Großteil der MKUltra-Akten vernichten.'),
  ('north', 'Oliver North', 'person', 'Oberstleutnant im Nationalen Sicherheitsrat', 'Zentrale Figur der Iran-Contra-Affäre.'),
  ('poindexter', 'John Poindexter', 'person', 'Nationaler Sicherheitsberater 1985 bis 1986', 'Billigte die Umleitung der Gelder an die Contras.'),
  ('snowden', 'Edward Snowden', 'person', 'früherer Mitarbeiter eines NSA-Dienstleisters', 'Gab 2013 Unterlagen über die Überwachung an Journalisten.'),
  ('braun', 'Markus Braun', 'person', 'früherer Vorstandschef von Wirecard', 'Steht seit 2022 in München vor Gericht.'),
  ('marsalek', 'Jan Marsalek', 'person', 'früherer Vorstand von Wirecard', 'Seit 2020 flüchtig und international gesucht.'),
  ('vdleyen', 'Ursula von der Leyen', 'person', 'Präsidentin der EU-Kommission', 'Ihre SMS mit dem Pfizer-Chef beschäftigten das EU-Gericht.')
ON CONFLICT (id) DO UPDATE SET name = EXCLUDED.name, kind = EXCLUDED.kind,
  role = EXCLUDED.role, summary = EXCLUDED.summary;

INSERT INTO public.tresor_entries (id, world, section, kind, title, summary, analysis, counter, framing, excerpt, lang, url, origin, date_from, date_to, date_text, place_name, place_lat, place_lng, evidence, sources, versions, transcript, sort) VALUES
  ('epstein-bibliothek', 'materie', 'Epstein-Akten', 'archiv', 'Die Epstein-Bibliothek des Justizministeriums', 'Alle Unterlagen, die das US-Justizministerium freigegeben hat, an einem Ort und durchsuchbar.', 'Seit dem Gesetz zur Offenlegung der Epstein-Akten vom November 2025 muss das Ministerium seine Unterlagen veröffentlichen. Die Bibliothek bündelt Gerichtsakten, Akten aus Anfragen nach dem Informationsfreiheitsgesetz, Videos und zwölf große Datenpakete. Die Namen der Opfer sind geschwärzt.', 'Kritiker bemängeln, dass vieles stark geschwärzt ist und Teile erst spät oder gar nicht erschienen. Das Ministerium beruft sich auf den Schutz der Opfer und laufender Verfahren.', '', '', 'en', 'https://www.justice.gov/epstein', 'US-Justizministerium', '2025-12-19'::date, NULL, 'seit Dezember 2025', 'Washington', 38.8977, -77.0365, 'belegt', '[{"titel": "Volltextsuche der Bibliothek", "url": "https://www.justice.gov/epstein/search"}, {"titel": "Alle Freigaben des Ministeriums", "url": "https://www.justice.gov/epstein/doj-disclosures"}]'::jsonb, '[]'::jsonb, '[]'::jsonb, 10),
  ('epstein-datenpakete', 'materie', 'Epstein-Akten', 'dokument', 'Die zwölf Datenpakete', 'Die großen Pakete mit Ermittlungsakten, die das Ministerium nach dem neuen Gesetz freigab.', 'Die Pakete enthalten Ermittlungsunterlagen von FBI und Staatsanwaltschaft: Vernehmungen, Beweislisten, Fotos von Räumen und Fundstücken, Schriftverkehr. Paket 1 ist der Einstieg, die übrigen folgen der Reihe nach.', 'Ein Teil der Dateien war schon aus den Prozessen bekannt. Was neu ist, lässt sich nur im Vergleich mit den früheren Gerichtsakten erkennen.', '', '', 'en', 'https://www.justice.gov/epstein/doj-disclosures/data-set-1-files', 'US-Justizministerium', '2025-12-19'::date, NULL, 'ab Dezember 2025', 'Washington', 38.8977, -77.0365, 'belegt', '[{"titel": "Paket 2", "url": "https://www.justice.gov/epstein/doj-disclosures/data-set-2-files"}, {"titel": "Paket 3", "url": "https://www.justice.gov/epstein/doj-disclosures/data-set-3-files"}, {"titel": "Paket 4", "url": "https://www.justice.gov/epstein/doj-disclosures/data-set-4-files"}, {"titel": "Paket 5", "url": "https://www.justice.gov/epstein/doj-disclosures/data-set-5-files"}, {"titel": "Paket 6", "url": "https://www.justice.gov/epstein/doj-disclosures/data-set-6-files"}, {"titel": "Paket 7", "url": "https://www.justice.gov/epstein/doj-disclosures/data-set-7-files"}, {"titel": "Paket 8", "url": "https://www.justice.gov/epstein/doj-disclosures/data-set-8-files"}, {"titel": "Paket 9", "url": "https://www.justice.gov/epstein/doj-disclosures/data-set-9-files"}, {"titel": "Paket 10", "url": "https://www.justice.gov/epstein/doj-disclosures/data-set-10-files"}, {"titel": "Paket 11", "url": "https://www.justice.gov/epstein/doj-disclosures/data-set-11-files"}, {"titel": "Paket 12", "url": "https://www.justice.gov/epstein/doj-disclosures/data-set-12-files"}]'::jsonb, '[]'::jsonb, '[]'::jsonb, 20),
  ('epstein-erste-phase', 'materie', 'Epstein-Akten', 'dokument', 'Fluglisten und Kontaktbuch: die erste Freigabe', 'Im Februar 2025 veröffentlichte das Ministerium Fluglisten, das geschwärzte Kontaktbuch und eine Beweisliste.', 'Die Fluglisten der Privatflugzeuge zeigen, wer wann mitflog. Das Kontaktbuch enthält Namen und Nummern aus Epsteins Umfeld. Ein Eintrag in einer Liste beweist keine Straftat: Viele Kontakte waren geschäftlich oder gesellschaftlich.', 'Fast alles davon war schon aus dem Maxwell-Prozess 2021 und aus Presseberichten bekannt. Die erhoffte Liste von Kunden gab es nicht.', '', '', 'en', 'https://www.justice.gov/epstein/doj-disclosures/first-phase-declassified-epstein-files', 'US-Justizministerium', '2025-02-27'::date, NULL, '27. Februar 2025', 'Washington', 38.8977, -77.0365, 'belegt', '[{"titel": "Mitteilung des Ministeriums", "url": "https://www.justice.gov/opa/pr/attorney-general-pamela-bondi-releases-first-phase-declassified-epstein-files"}]'::jsonb, '[]'::jsonb, '[]'::jsonb, 30),
  ('epstein-video', 'materie', 'Epstein-Akten', 'video', 'Die Aufnahmen aus dem Gefängnis', 'Videos der Gefängnisbehörde aus der Nacht, in der Epstein starb.', 'Im Juli 2025 gab das Ministerium rund elf Stunden Aufnahmen einer Kamera vor dem Zellentrakt frei. Sie sollen zeigen, dass niemand den Bereich betrat. In der Datei fehlt kurz vor Mitternacht eine Minute.', 'Das Ministerium erklärt die fehlende Minute mit dem täglichen Neustart der Aufnahme. Unabhängige Auswertungen der Datei fanden Hinweise, dass sie aus mehreren Teilen zusammengesetzt wurde. Die Frage ist offen.', '', '', 'en', 'https://www.justice.gov/epstein/doj-disclosures/bop-video-footage', 'US-Gefängnisbehörde', '2019-08-09'::date, '2019-08-10'::date, 'Nacht zum 10. August 2019', 'Untersuchungsgefängnis MCC, New York', 40.713, -74.001, 'umstritten', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 40),
  ('epstein-tod-bericht', 'materie', 'Epstein-Akten', 'analyse', 'Wie Epstein in Haft starb: der Prüfbericht', 'Der Generalinspekteur des Justizministeriums untersuchte 2023 die Fehler im Gefängnis.', 'Der Bericht zählt Versäumnisse auf: Epstein blieb allein in der Zelle, die Wachen machten ihre Runden nicht und fälschten Protokolle, Kameras liefen nicht richtig. Er hält die Feststellung der Gerichtsmedizin aufrecht, dass es ein Suizid war.', 'Ein von Epsteins Bruder beauftragter Pathologe deutete die Verletzungen eher als Erwürgen. Gerichtsmedizin und Bericht widersprechen ihm.', '', 'The combination of negligence, misconduct, and outright job performance failures documented in this report all contributed to an environment in which arguably one of the most notorious inmates in BOP''s custody was provided with the opportunity to take his own life.', 'en', 'https://oig.justice.gov/sites/default/files/reports/23-085.pdf', 'Generalinspekteur des US-Justizministeriums', '2023-06-27'::date, NULL, 'Juni 2023', 'Untersuchungsgefängnis MCC, New York', 40.713, -74.001, 'umstritten', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 50),
  ('epstein-abkommen', 'materie', 'Epstein-Akten', 'analyse', 'Das milde Abkommen von 2007', 'Warum Epstein 2008 nur 13 Monate im Bezirksgefängnis saß: der Bericht der Berufsaufsicht.', '2007 schloss die Bundesstaatsanwaltschaft in Südflorida mit Epstein ein Abkommen: Er bekannte sich vor einem Gericht des Bundesstaats schuldig, dafür verzichtete der Bund auf eine Anklage. Die Opfer wurden darüber nicht informiert. Die Berufsaufsicht urteilte 2020, Staatsanwalt Acosta habe schlecht entschieden.', 'Ein Fehlverhalten im dienstrechtlichen Sinn stellte der Bericht nicht fest. Acosta verteidigte das Abkommen als einzigen sicheren Weg zu einer Verurteilung.', '', 'Acosta exercised poor judgment when he resolved the federal investigation of Epstein through the NPA.', 'en', 'https://www.justice.gov/opr/page/file/1336471/download', 'Berufsaufsicht des US-Justizministeriums', '2007-09-24'::date, NULL, 'Abkommen 2007, Bericht 2020', 'Palm Beach', 26.7056, -80.0364, 'belegt', '[{"titel": "Vernehmung von Acosta durch den Kongress", "url": "https://oversight.house.gov/release/oversight-committee-releases-acosta-transcript/"}]'::jsonb, '[]'::jsonb, '[]'::jsonb, 60),
  ('epstein-florida-2006', 'materie', 'Epstein-Akten', 'dokument', 'Die Grand Jury in Palm Beach 2006', 'Die Protokolle der ersten Anklage-Jury, 2024 auf Klage einer Zeitung freigegeben.', '2006 erhob eine Grand Jury in Palm Beach nur eine leichte Anklage. Die Palm Beach Post klagte auf Herausgabe der Protokolle und bekam 2024 recht. Sie zeigen, wie viel die Ermittler damals schon wussten.', '', '', '', 'en', 'https://www.justice.gov/epstein/doj-disclosures/court-records-state-florida-v-epstein-no-50-2006-cf-009454-axxx-mb-fla-15th-cir-ct-2006', 'Gericht in Palm Beach, über das US-Justizministerium', '2006-07-19'::date, NULL, '2006, freigegeben 2024', 'Palm Beach', 26.7056, -80.0364, 'belegt', '[{"titel": "Klage der Zeitung auf Freigabe", "url": "https://www.justice.gov/epstein/doj-disclosures/court-records-ca-florida-holdings-llc-publisher-palm-beach-post-v-aronberg-no-50-2019-ca-014681-xxxx-mb"}, {"titel": "Verfahren um die Grand-Jury-Akten des Bundes 2025", "url": "https://www.justice.gov/epstein/doj-disclosures/court-records-re-grand-jury-05-02-wpb-07-103-wpb-no-925-mc-80920-sd-fla-2025"}]'::jsonb, '[]'::jsonb, '[]'::jsonb, 70),
  ('epstein-anklage-2019', 'materie', 'Epstein-Akten', 'dokument', 'Die Anklage in New York 2019', 'Die Akten des Strafverfahrens wegen Menschenhandels, das mit Epsteins Tod endete.', 'Im Juli 2019 wurde Epstein in New York festgenommen und wegen Sexhandels mit Minderjährigen angeklagt. Zum Prozess kam es nicht mehr. Die Akte enthält Anklageschrift, Haftanträge und die Einstellung des Verfahrens.', '', '', '', 'en', 'https://www.justice.gov/epstein/doj-disclosures/court-records-united-states-v-epstein-no-119-cr-00490-sdny-2019', 'Bundesgericht New York', '2019-07-06'::date, '2019-08-29'::date, 'Juli bis August 2019', 'New York', 40.7685, -73.9665, 'belegt', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 80),
  ('epstein-maxwell-prozess', 'materie', 'Epstein-Akten', 'dokument', 'Der Prozess gegen Ghislaine Maxwell', 'Strafakte, Beweisstücke und Urteil des Verfahrens von 2021.', 'Die Jury sprach Maxwell im Dezember 2021 in fünf Punkten schuldig, darunter Sexhandel mit einer Minderjährigen. Sie bekam 20 Jahre Haft. Im Prozess wurden auch die Fluglisten als Beweis gezeigt.', 'Maxwell bestreitet die Taten und berief sich erfolglos auf Epsteins Abkommen von 2007.', '', '', 'en', 'https://www.justice.gov/epstein/doj-disclosures/court-records-united-states-v-maxwell-no-120-cr-00330-sdny-2020', 'Bundesgericht New York', '2021-11-29'::date, '2022-06-28'::date, '2021 bis 2022', 'New York', 40.7685, -73.9665, 'belegt', '[{"titel": "Antrag beim Obersten Gerichtshof 2025", "url": "https://www.justice.gov/epstein/doj-disclosures/court-records-maxwell-v-united-states-no-24-1073-us-2025-petition-cert"}]'::jsonb, '[]'::jsonb, '[]'::jsonb, 90),
  ('epstein-maxwell-befragung', 'materie', 'Epstein-Akten', 'ton', 'Die Befragung von Maxwell 2025', 'Tonaufnahmen und Abschrift ihres zweitägigen Gesprächs mit dem Vize-Justizminister.', 'Im Juli 2025 befragte der stellvertretende Justizminister Maxwell zwei Tage lang. Das Ministerium veröffentlichte im August Aufnahmen und Abschrift. Sie sagte, sie habe nichts Belastendes über prominente Personen gesehen.', 'Maxwell sitzt eine lange Strafe ab und hofft auf Milderung. Ihre Aussagen sind deshalb mit Vorsicht zu lesen.', '', '', 'en', 'https://www.justice.gov/epstein/doj-disclosures/maxwell-proffer', 'US-Justizministerium', '2025-07-24'::date, '2025-07-25'::date, 'Juli 2025', 'Tallahassee', 30.4383, -84.2807, 'umstritten', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 100),
  ('epstein-zivilklage-2015', 'materie', 'Epstein-Akten', 'dokument', 'Die Zivilklage gegen Maxwell 2015', 'Die Akten, deren Entsiegelung 2019 und 2024 viele Namen aus Epsteins Umfeld öffentlich machte.', 'Eine Betroffene verklagte Maxwell 2015 wegen Verleumdung. Die Akten wurden in Schritten entsiegelt. Wer darin genannt wird, ist nicht automatisch beschuldigt: Viele Namen tauchen nur als Bekannte oder Zeugen auf.', '', '', '', 'en', 'https://www.justice.gov/epstein/doj-disclosures/court-records-v-maxwell-no-115-cv-07433-sdny-2015', 'Bundesgericht New York', '2015-09-21'::date, NULL, '2015, entsiegelt 2019 und 2024', 'New York', 40.7685, -73.9665, 'belegt', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 110),
  ('epstein-jpmorgan', 'materie', 'Epstein-Akten', 'dokument', 'Die Bank und Epstein', 'Die Klage der US-Jungferninseln gegen JPMorgan: wie die Bank Epstein jahrelang als Kunden hielt.', 'Die Klage legte E-Mails offen, in denen Mitarbeiter der Bank vor Epstein warnten, während er Kunde blieb. JPMorgan schloss 2023 einen Vergleich über 75 Millionen Dollar mit den Jungferninseln und zahlte zusätzlich an Betroffene.', 'Die Bank gestand kein Fehlverhalten ein. Sie gab ihrem früheren Manager Staley die Verantwortung.', '', '', 'en', 'https://www.justice.gov/epstein/doj-disclosures/court-records-government-united-states-virgin-islands-v-jpmorgan-chase-bank-na-no-122-cv-10904-sdny-2022', 'Bundesgericht New York', '2022-12-27'::date, '2023-09-26'::date, '2022 bis 2023', 'Little St. James, Jungferninseln', 18.3, -64.8256, 'belegt', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 120),
  ('epstein-fbi', 'materie', 'Epstein-Akten', 'dokument', 'Die Akten des FBI', 'Was das FBI auf Anfragen nach dem Informationsfreiheitsgesetz herausgab.', '', '', '', '', 'en', 'https://www.justice.gov/epstein/doj-disclosures/foia-federal-bureau-investigation-fbi', 'FBI', NULL, NULL, 'seit 2019', 'Washington', 38.8977, -77.0365, 'belegt', '[{"titel": "Epstein-Akte im FBI-Archiv The Vault", "url": "https://vault.fbi.gov/jeffrey-epstein"}, {"titel": "Schriftverkehr und Vermerke des Ministeriums", "url": "https://www.justice.gov/epstein/doj-disclosures/memoranda-and-correspondence"}]'::jsonb, '[]'::jsonb, '[]'::jsonb, 130),
  ('epstein-kongress', 'materie', 'Epstein-Akten', 'nachricht', 'Der Kongress: Nachlass, E-Mails und Geburtstagsbuch', 'Der Aufsichtsausschuss des Repräsentantenhauses veröffentlichte Unterlagen aus Epsteins Nachlass.', 'Der Ausschuss forderte 2025 Unterlagen vom Nachlass und vom Ministerium an und stellte sie online: E-Mails, Kalender, Fotos und ein Album zu Epsteins 50. Geburtstag mit Grüßen bekannter Personen. Der Ausschuss legte auch einen Bericht über die Fehler der Behörden vor.', 'Beide Parteien lesen dieselben Unterlagen sehr verschieden. Ein Gruß oder eine E-Mail zeigt eine Bekanntschaft, keine Tat.', '', '', 'en', 'https://oversight.house.gov/release/oversight-committee-releases-additional-epstein-estate-documents/', 'Aufsichtsausschuss des US-Repräsentantenhauses', '2025-09-08'::date, NULL, '2025', 'Washington', 38.8977, -77.0365, 'belegt', '[{"titel": "Unterlagen des Ministeriums an den Kongress", "url": "https://oversight.house.gov/release/oversight-committee-releases-epstein-records-provided-by-the-department-of-justice/"}, {"titel": "Bericht über das Versagen der Behörden", "url": "https://oversight.house.gov/release/house-oversight-committee-releases-report-on-the-federal-governments-mishandling-of-epstein-and-maxwell-criminal-investigations/"}]'::jsonb, '[]'::jsonb, '[]'::jsonb, 140),
  ('northwoods-original', 'materie', 'Machenschaften', 'dokument', 'Northwoods: die Vorlage im Original', 'Die US-Stabschefs schlugen 1962 vor, Anschläge zu inszenieren und sie Kuba anzulasten.', 'Die Vorlage listet erfundene Angriffe auf: ein gesprengtes Schiff in Guantanamo, Terror in Miami, ein vorgetäuschter Flugzeugabschuss. Ziel war ein Vorwand für einen Krieg. Verteidigungsminister McNamara und Präsident Kennedy lehnten ab. Lemnitzer musste den Vorsitz noch im selben Jahr abgeben.', 'Umgesetzt wurde nichts davon. Das Papier zeigt, was geplant wurde, nicht was geschah.', '', 'We could blow up a U.S. ship in Guantanamo Bay and blame Cuba.', 'en', 'https://nsarchive2.gwu.edu/news/20010430/northwoods.pdf', 'National Security Archive, freigegeben 1997', '1962-03-13'::date, NULL, '13. März 1962', 'Pentagon', 38.8719, -77.0563, 'belegt', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 150),
  ('cointelpro-church', 'materie', 'Machenschaften', 'dokument', 'COINTELPRO: der Bericht des Senats', 'Band III des Church-Ausschusses: wie das FBI Bürgerbewegungen ausspähte und zersetzte.', 'Das FBI schrieb anonyme Briefe, streute Gerüchte und spielte Gruppen gegeneinander aus, auch gegen Martin Luther King. Der Senat legte das 1976 auf über tausend Seiten offen.', '', '', 'The Bureau conducted a sophisticated vigilante operation aimed squarely at preventing the exercise of First Amendment rights of speech and association.', 'en', 'https://www.intelligence.senate.gov/sites/default/files/94755_III.pdf', 'US-Senat, Church-Ausschuss 1976', '1956-01-01'::date, '1971-04-28'::date, '1956 bis 1971', 'FBI-Zentrale, Washington', 38.8951, -77.0249, 'belegt', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 160),
  ('folter-bericht', 'materie', 'Machenschaften', 'dokument', 'Der Folterbericht des Senats', 'Die Zusammenfassung der Untersuchung über die Verhöre der CIA nach 2001.', 'Der Geheimdienstausschuss wertete Millionen Seiten aus. Ergebnis: Die harten Verhörmethoden waren brutaler als zugegeben und brachten keine Erkenntnisse, die nicht auch anders zu gewinnen waren. Veröffentlicht wurde 2014 nur die geschwärzte Zusammenfassung.', 'Die CIA und frühere Leiter widersprachen in einer eigenen Stellungnahme und nennen Erfolge durch die Verhöre.', '', 'The CIA''s use of its enhanced interrogation techniques was not an effective means of acquiring intelligence or gaining cooperation from detainees.', 'en', 'https://www.intelligence.senate.gov/sites/default/files/publications/CRPT-113srpt288.pdf', 'US-Senat 2014', '2002-01-01'::date, '2008-12-31'::date, '2002 bis 2008', 'CIA-Zentrale, Langley', 38.9516, -77.1467, 'umstritten', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 170),
  ('iran-contra-walsh', 'materie', 'Machenschaften', 'dokument', 'Iran-Contra: der Bericht des Sonderermittlers', 'Der Abschlussbericht von Lawrence Walsh über Waffen für den Iran und Geld für die Contras.', 'Die Regierung Reagan verkaufte heimlich Waffen an den Iran und leitete Erlöse an die Contra-Rebellen in Nicaragua, obwohl der Kongress das verboten hatte. Walsh klagte 14 Personen an. Mehrere Urteile wurden aufgehoben, andere durch Begnadigungen 1992 beendet.', '', '', '', 'en', 'https://irp.fas.org/offdocs/walsh/', 'Unabhängiger Sonderermittler 1993', '1985-08-20'::date, '1993-01-18'::date, '1985 bis 1993', 'Washington', 38.8977, -77.0365, 'belegt', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 180),
  ('snowden-dokumente', 'materie', 'Machenschaften', 'dokument', 'Die Snowden-Dokumente im Original', 'Alle von der Presse veröffentlichten NSA-Folien und Papiere, gesammelt von der EFF.', 'Die Sammlung ordnet jedes Dokument dem Bericht zu, in dem es erschien. Darunter PRISM, XKeyscore und das Abhören befreundeter Regierungen. Die Folien sind Originale, aber oft nur Ausschnitte aus größeren Unterlagen.', '', '', '', 'en', 'https://www.eff.org/nsa-spying/nsadocs', 'Electronic Frontier Foundation', '2013-06-05'::date, NULL, 'ab Juni 2013', 'NSA, Fort Meade', 39.1086, -76.7707, 'belegt', '[{"titel": "Abschlussbericht des NSA-Untersuchungsausschusses", "url": "https://dserver.bundestag.de/btd/18/128/1812850.pdf"}]'::jsonb, '[]'::jsonb, '[]'::jsonb, 190),
  ('cumex-files', 'materie', 'Machenschaften', 'analyse', 'Die CumEx-Files', 'Die gemeinsame Recherche von Redaktionen aus vielen Ländern über den größten Steuerraub Europas.', 'Banken und Investoren ließen sich eine nur einmal gezahlte Steuer mehrfach erstatten. Der Schaden geht in Europa in die Dutzende Milliarden. Der Bundesgerichtshof stellte 2021 klar, dass das strafbar ist.', 'Beteiligte beriefen sich lange auf eine Lücke im Gesetz. Diese Sicht hat der Bundesgerichtshof verworfen.', '', '', 'de', 'https://cumex-files.com/', 'CORRECTIV und Partner', '2001-01-01'::date, '2012-01-01'::date, 'etwa 2001 bis 2012', 'Frankfurt am Main', 50.1109, 8.6821, 'belegt', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 200),
  ('wirecard-kpmg', 'materie', 'Machenschaften', 'dokument', 'Wirecard: der Bericht der Sonderprüfung', 'Der Bericht von KPMG aus dem April 2020, der die fehlenden 1,9 Milliarden ins Rollen brachte.', 'Die Prüfer konnten für einen Großteil der Umsätze in Asien keine Belege finden. Zwei Monate später gab Wirecard zu, dass das Geld wohl nie existierte, und meldete Insolvenz an.', '', '', '', 'de', 'https://web.archive.org/web/20200428084857/https://www.wirecard.com/uploads/Bericht_Sonderpruefung_KPMG.pdf', 'KPMG, gesichert im Internet Archive', '2020-04-28'::date, NULL, 'April 2020', 'Aschheim bei München', 48.1712, 11.7166, 'belegt', '[{"titel": "Abschlussbericht des Untersuchungsausschusses", "url": "https://dserver.bundestag.de/btd/19/309/1930900.pdf"}]'::jsonb, '[]'::jsonb, '[]'::jsonb, 210),
  ('nsu-akten-hessen', 'materie', 'Machenschaften', 'dokument', 'Die NSU-Akten aus Hessen', 'Der lange geheime Prüfbericht des hessischen Verfassungsschutzes, 2022 von der Presse veröffentlicht.', 'Hessen wollte den Bericht über die eigene Arbeit zum Rechtsextremismus jahrzehntelang sperren. ZDF Magazin Royale und FragDenStaat machten ihn öffentlich. Er zeigt Lücken und liegen gebliebene Hinweise.', 'Der Bericht belegt Versäumnisse, aber kein Wissen des Amtes von den Morden des NSU.', '', '', 'de', 'https://nsuakten.gratis/', 'ZDF Magazin Royale und FragDenStaat', '2022-10-28'::date, NULL, 'Oktober 2022', 'Wiesbaden', 50.0782, 8.2398, 'belegt', '[{"titel": "Abschlussbericht des NSU-Ausschusses im Bundestag", "url": "https://dserver.bundestag.de/btd/17/146/1714600.pdf"}]'::jsonb, '[]'::jsonb, '[]'::jsonb, 220),
  ('bnd-nazis-iwg', 'materie', 'Machenschaften', 'archiv', 'Der BND und die alten Nazis', 'Die US-Akten zur Organisation Gehlen, aus der der BND hervorging.', 'Ein US-Gesetz von 1998 zwang die Dienste, ihre Akten zu NS-Verbrechern freizugeben. Darin steht, wie viele frühere SS- und Gestapo-Leute in der Organisation Gehlen und im frühen BND arbeiteten.', '', '', '', 'en', 'https://www.archives.gov/iwg', 'US-Nationalarchiv', '1946-01-01'::date, '1968-12-31'::date, '1946 bis 1968', 'Pullach', 48.0606, 11.5215, 'belegt', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 230),
  ('treuhand-akten', 'materie', 'Machenschaften', 'archiv', 'Die Akten der Treuhand', 'Die Unterlagen der Treuhandanstalt liegen im Bundesarchiv und sind nach Ablauf der Sperrfrist einsehbar.', 'Die Treuhand verkaufte oder schloss nach 1990 Tausende Betriebe der DDR. Bis heute wird gestritten, wo Fehler, Betrug oder politische Absicht lagen. In der Datenbank des Bundesarchivs lassen sich die Akten einzelner Betriebe suchen.', '', '', '', 'de', 'https://invenio.bundesarchiv.de/', 'Bundesarchiv', '1990-03-01'::date, '1994-12-31'::date, '1990 bis 1994', 'Berlin', 52.5089, 13.3833, 'belegt', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 240),
  ('collateral-murder', 'materie', 'Machenschaften', 'video', 'Collateral Murder: das Video aus Bagdad', 'Die Aufnahme aus einem US-Hubschrauber, 2010 von WikiLeaks veröffentlicht.', 'Das Video zeigt den Angriff auf eine Gruppe in Bagdad 2007, bei dem auch zwei Mitarbeiter von Reuters starben. Die Soldaten hielten die Kameras für Waffen.', 'Das US-Militär prüfte den Einsatz und stellte kein Fehlverhalten der Soldaten fest.', '', '', 'en', 'https://collateralmurder.wikileaks.org/', 'WikiLeaks', '2007-07-12'::date, NULL, '12. Juli 2007', 'Bagdad', 33.3152, 44.4661, 'umstritten', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 250),
  ('wikileaks-suche', 'materie', 'Leaks', 'archiv', 'WikiLeaks durchsuchen', 'Die Suche über alle Veröffentlichungen von WikiLeaks.', '', '', '', '', 'en', 'https://search.wikileaks.org/', 'WikiLeaks', NULL, NULL, 'seit 2006', NULL, NULL, NULL, 'belegt', '[{"titel": "Startseite von WikiLeaks", "url": "https://wikileaks.org/"}]'::jsonb, '[]'::jsonb, '[]'::jsonb, 260),
  ('wikileaks-depeschen', 'materie', 'Leaks', 'archiv', 'Die Depeschen der US-Botschaften', 'Hunderttausende diplomatische Berichte, durchsuchbar nach Land, Jahr und Stichwort.', 'Die Botschaften schrieben ehrlich, was sie über Regierungen und Politiker dachten. Viele Depeschen sind Einschätzungen von Diplomaten, keine Tatsachen.', '', '', '', 'en', 'https://wikileaks.org/plusd/', 'WikiLeaks', '1966-01-01'::date, '2010-02-28'::date, '1966 bis 2010', NULL, NULL, NULL, 'belegt', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 270),
  ('vault7', 'materie', 'Leaks', 'dokument', 'Vault 7: die Werkzeuge der CIA', 'Unterlagen zu Programmen, mit denen die CIA Handys, Fernseher und Computer angreift.', 'Die Dokumente beschreiben Programme zum Eindringen in Geräte. Der Programmierer, der sie weitergab, wurde 2022 verurteilt.', '', '', '', 'en', 'https://wikileaks.org/ciav7p1/', 'WikiLeaks', '2017-03-07'::date, NULL, 'ab März 2017', 'CIA-Zentrale, Langley', 38.9516, -77.1467, 'belegt', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 280),
  ('cryptome', 'materie', 'Leaks', 'archiv', 'Cryptome', 'Eines der ältesten Archive für geleakte und freigegebene Papiere über Geheimdienste, seit 1996.', '', '', '', '', 'en', 'https://cryptome.org/', 'Cryptome', NULL, NULL, 'seit 1996', NULL, NULL, NULL, 'belegt', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 290),
  ('offshore-suche', 'materie', 'Leaks', 'archiv', 'Briefkastenfirmen direkt suchen', 'Die Datenbank des ICIJ mit Panama, Paradise und Pandora Papers: Namen oder Firmen eingeben.', 'Eine Firma im Ausland ist nicht verboten. Verdächtig wird es erst, wenn damit Steuern hinterzogen oder Geld versteckt wird.', '', '', '', 'en', 'https://offshoreleaks.icij.org/search?q=', 'Internationales Netzwerk investigativer Journalisten', NULL, NULL, '', NULL, NULL, NULL, 'belegt', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 300),
  ('pandora-papers', 'materie', 'Leaks', 'analyse', 'Die Pandora Papers', 'Fast zwölf Millionen Dateien von Dienstleistern für Briefkastenfirmen, 2021 ausgewertet.', '', '', '', '', 'en', 'https://www.icij.org/investigations/pandora-papers/', 'ICIJ', '2021-10-03'::date, NULL, 'Oktober 2021', NULL, NULL, NULL, 'belegt', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 310),
  ('fincen-files', 'materie', 'Leaks', 'analyse', 'Die FinCEN Files', 'Verdachtsmeldungen von Banken an die US-Finanzaufsicht über Geldwäsche in Billionenhöhe.', '', '', '', '', 'en', 'https://www.icij.org/investigations/fincen-files/', 'ICIJ', '2020-09-20'::date, NULL, 'September 2020', NULL, NULL, NULL, 'belegt', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 320),
  ('china-cables', 'materie', 'Leaks', 'dokument', 'Die China Cables', 'Interne Anweisungen zu den Lagern für Uiguren in Xinjiang.', '', 'China nennt die Lager Schulen zur Berufsausbildung und die Papiere Fälschungen.', '', '', 'en', 'https://www.icij.org/investigations/china-cables/', 'ICIJ', '2019-11-24'::date, NULL, 'November 2019', 'Xinjiang', 43.8256, 87.6168, 'belegt', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 330),
  ('family-jewels', 'materie', 'Geheimdienst-Akten', 'dokument', 'Die Familienjuwelen der CIA', 'Die interne Liste der CIA von 1973 über ihre eigenen Gesetzesbrüche, darunter Mockingbird.', 'Direktor Schlesinger ließ alle Mitarbeiter melden, was gegen Gesetze verstieß. Heraus kamen fast 700 Seiten: Mordpläne, Bespitzelung von Journalisten unter dem Namen Mockingbird, Postöffnung. Freigegeben wurde die Liste 2007.', '', '', '', 'en', 'https://nsarchive2.gwu.edu/NSAEBB/NSAEBB222/family_jewels_full_ocr.pdf', 'CIA, freigegeben 2007', '1973-05-16'::date, NULL, '1973, freigegeben 2007', 'CIA-Zentrale, Langley', 38.9516, -77.1467, 'belegt', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 340),
  ('jfk-2025', 'materie', 'Geheimdienst-Akten', 'archiv', 'Die JFK-Akten von 2025', 'Die bisher geschwärzten Akten zum Kennedy-Mord, 2025 ohne Schwärzungen freigegeben.', 'Das Nationalarchiv stellte im März 2025 Zehntausende Seiten online. Neu sind vor allem Details zu Operationen der CIA. Einen Beweis für einen anderen Täter enthalten sie nicht.', '', '', '', 'en', 'https://www.archives.gov/research/jfk/release-2025', 'US-Nationalarchiv', '1963-11-22'::date, NULL, 'freigegeben 2025', 'Dallas', 32.779, -96.8084, 'umstritten', '[{"titel": "JFK-Sammlung im Lesesaal der CIA", "url": "https://www.cia.gov/readingroom/collection/jfk-assassination-records"}, {"titel": "Alle JFK-Bestände des Nationalarchivs", "url": "https://www.archives.gov/research/jfk"}]'::jsonb, '[]'::jsonb, '[]'::jsonb, 350),
  ('rfk-akten', 'materie', 'Geheimdienst-Akten', 'archiv', 'Die Akten zum Mord an Robert Kennedy', 'Die 2025 freigegebenen Unterlagen zum Attentat von 1968.', '', '', '', '', 'en', 'https://www.archives.gov/research/rfk', 'US-Nationalarchiv', '1968-06-05'::date, NULL, '1968, freigegeben 2025', 'Los Angeles', 34.0617, -118.2973, 'belegt', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 360),
  ('mlk-akten', 'materie', 'Geheimdienst-Akten', 'archiv', 'Die Akten zu Martin Luther King', 'Die 2025 freigegebenen FBI-Unterlagen über King und seine Ermordung.', '', '', '', '', 'en', 'https://www.archives.gov/research/mlk', 'US-Nationalarchiv', '1968-04-04'::date, NULL, '1968, freigegeben 2025', 'Memphis', 35.1345, -90.0577, 'belegt', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 370),
  ('nsa-freigaben', 'materie', 'Geheimdienst-Akten', 'archiv', 'Freigegebene Papiere der NSA', 'Was der größte Abhördienst der Welt selbst freigegeben hat, nach Themen geordnet.', '', '', '', '', 'en', 'https://www.nsa.gov/news-features/declassified-documents/', 'NSA', NULL, NULL, '', 'NSA, Fort Meade', 39.1086, -76.7707, 'belegt', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 380),
  ('black-vault', 'materie', 'Geheimdienst-Akten', 'archiv', 'The Black Vault', 'Millionen Seiten, die ein einzelner Rechercheur seit 1996 mit Anfragen freibekam.', '', '', '', '', 'en', 'https://www.theblackvault.com/documentarchive/', 'The Black Vault', NULL, NULL, 'seit 1996', NULL, NULL, NULL, 'belegt', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 390),
  ('wilson-archiv', 'materie', 'Geheimdienst-Akten', 'archiv', 'Die Akten des Kalten Krieges', 'Übersetzte Originale aus Archiven in Moskau, Ostberlin, Peking und anderswo.', 'Die Datenbank selbst ist zurzeit nicht erreichbar (Stand Dezember 2026). Der Link führt zum Geschichtsprogramm, das sie aufgebaut hat.', '', '', '', 'en', 'https://www.wilsoncenter.org/program/history-and-public-policy-program', 'Wilson Center', NULL, NULL, '', NULL, NULL, NULL, 'belegt', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 400),
  ('bnd-bestand', 'materie', 'Geheimdienst-Akten', 'archiv', 'Der BND im Bundesarchiv', 'Die abgegebenen Akten des Bundesnachrichtendienstes stehen im Bestand B 206.', 'In der Datenbank des Bundesarchivs nach "B 206" suchen. Viele Akten sind noch gesperrt, ältere lassen sich bestellen.', '', '', '', 'de', 'https://invenio.bundesarchiv.de/', 'Bundesarchiv', NULL, NULL, '', 'Koblenz', 50.3569, 7.589, 'belegt', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 410),
  ('mein-kampf-edition', 'materie', 'Verbotene Bücher', 'buch', '"Mein Kampf" in der kritischen Ausgabe', 'Die wissenschaftliche Ausgabe des Instituts für Zeitgeschichte, kostenlos online.', 'Rund 3.500 Anmerkungen stellen jede Behauptung Hitlers neben die Wirklichkeit. Seit 2016 ist der Text gemeinfrei. Die kommentierte Ausgabe ist der sachliche Weg, ihn zu lesen.', '', 'Das Buch ist Propaganda voller Hass. Die Ausgabe widerlegt sie Satz für Satz.', '', 'de', 'https://www.mein-kampf-edition.de/', 'Institut für Zeitgeschichte München', '1925-07-18'::date, NULL, '1925, kritische Ausgabe 2016', 'München', 48.147, 11.577, 'belegt', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 420),
  ('protokolle-original', 'materie', 'Verbotene Bücher', 'buch', 'Die "Protokolle der Weisen von Zion"', 'Eine nachgewiesene Fälschung aus dem Zarenreich, hier im Original zum Prüfen.', 'Der Text gibt vor, Pläne einer jüdischen Weltverschwörung zu zeigen. Er erschien 1903 in Russland, vermutlich aus dem Umfeld der zaristischen Geheimpolizei. Große Teile sind von einer französischen Satire auf Napoleon III. abgeschrieben, die mit Juden nichts zu tun hat.', 'Nachweise der Fälschung: die Times deckte 1921 die abgeschriebenen Stellen auf; ein Gericht in Bern stellte 1935 die Fälschung fest (das Urteil wurde 1937 aus formalen Gründen aufgehoben, die Fälschung bestritt das Gericht nicht); die Vorlage von Maurice Joly von 1864 liegt zum Vergleich bereit.', 'Nachgewiesene Fälschung. Die Nationalsozialisten nutzten sie für ihre Hetze.', '', 'en', 'https://en.wikisource.org/wiki/The_Protocols_of_the_Meetings_of_the_Learned_Elders_of_Zion', 'Wikisource, gemeinfrei', '1903-08-26'::date, NULL, '1903', NULL, NULL, NULL, 'widerlegt', '[{"titel": "Die Vorlage: Jolys Dialog in der Unterwelt, 1864", "url": "https://fr.wikisource.org/wiki/Dialogue_aux_enfers_entre_Machiavel_et_Montesquieu"}, {"titel": "Herman Bernstein: Die Geschichte einer Lüge, 1921", "url": "https://en.wikisource.org/wiki/The_History_of_a_Lie"}, {"titel": "Der Berner Prozess 1933 bis 1935", "url": "https://de.wikipedia.org/wiki/Berner_Prozess"}, {"titel": "Einordnung des Holocaust-Museums", "url": "https://encyclopedia.ushmm.org/content/de/article/protocols-of-the-elders-of-zion"}, {"titel": "Überblick", "url": "https://de.wikipedia.org/wiki/Protokolle_der_Weisen_von_Zion"}]'::jsonb, '[]'::jsonb, '[]'::jsonb, 430),
  ('index-1881', 'materie', 'Verbotene Bücher', 'buch', 'Das Verzeichnis der verbotenen Bücher', 'Der Index der katholischen Kirche, Ausgabe von 1881.', 'Über 400 Jahre führte die Kirche eine Liste von Büchern, die Gläubige nicht lesen durften, darunter Werke von Galilei, Kant und Voltaire. 1966 wurde der Index abgeschafft.', '', '', '', 'la', 'https://archive.org/details/index_librorum_prohibitorum_1881-leonis_xiii', 'Internet Archive, gemeinfrei', '1559-01-01'::date, '1966-06-14'::date, '1559 bis 1966', 'Vatikan', 41.9029, 12.4534, 'belegt', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 440),
  ('candide', 'materie', 'Verbotene Bücher', 'buch', 'Voltaire: Candide', 'Die Satire von 1759, in Paris und Genf verboten und auf dem Index.', '', '', '', '', 'en', 'https://www.gutenberg.org/ebooks/19942', 'Project Gutenberg, gemeinfrei', '1759-01-15'::date, NULL, '1759', NULL, NULL, NULL, 'belegt', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 450),
  ('paine-vernunft', 'materie', 'Verbotene Bücher', 'buch', 'Thomas Paine: Das Zeitalter der Vernunft', 'Die Kritik an der Kirche, für deren Verkauf in England Drucker ins Gefängnis kamen.', '', '', '', '', 'en', 'https://www.gutenberg.org/ebooks/3743', 'Project Gutenberg, gemeinfrei', '1794-01-01'::date, NULL, '1794', NULL, NULL, NULL, 'belegt', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 460),
  ('buecherverbrennung', 'materie', 'Verbotene Bücher', 'analyse', 'Die Bücherverbrennung 1933', 'Was die Nationalsozialisten am 10. Mai 1933 verbrannten, und die Werke, die heute frei sind.', 'Studenten verbrannten in vielen Städten Bücher von Heine, Tucholsky, Freud, Marx und vielen anderen. Die Werke von Heine und Tucholsky sind gemeinfrei und hier vollständig zu lesen.', '', '', '', 'de', 'https://de.wikipedia.org/wiki/B%C3%BCcherverbrennung_1933_in_Deutschland', 'Wikipedia', '1933-05-10'::date, NULL, '10. Mai 1933', 'Bebelplatz, Berlin', 52.5163, 13.3943, 'belegt', '[{"titel": "Heinrich Heine: alle Werke", "url": "https://www.projekt-gutenberg.org/autoren/namen/heine.html"}, {"titel": "Kurt Tucholsky: alle Werke", "url": "https://www.projekt-gutenberg.org/autoren/namen/tucholsk.html"}]'::jsonb, '[]'::jsonb, '[]'::jsonb, 470),
  ('mkultra-rockefeller', 'energie', 'Bewusstsein im Visier', 'dokument', 'MKUltra im Bericht der Rockefeller-Kommission', 'Der Bericht von 1975, der die Drogenversuche der CIA an ahnungslosen Menschen erstmals amtlich machte.', 'Die CIA gab Menschen ohne ihr Wissen LSD, um Verhöre und Kontrolle über den Willen zu erforschen. Der Wissenschaftler Frank Olson stürzte 1953 nach einem solchen Versuch aus einem Fenster. Die meisten Akten ließ Helms 1973 vernichten.', 'Ob Olsons Tod ein Unfall, Suizid oder Mord war, ist bis heute umstritten.', '', '', 'en', 'https://www.fordlibrarymuseum.gov/library/document/0005/1561495.pdf', 'Rockefeller-Kommission 1975', '1953-04-13'::date, '1973-01-31'::date, '1953 bis 1973', 'CIA-Zentrale, Langley', 38.9516, -77.1467, 'belegt', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 480),
  ('edgewood', 'energie', 'Bewusstsein im Visier', 'dokument', 'Die Versuche von Edgewood', 'Die US-Armee testete von 1955 bis 1975 Drogen und Kampfstoffe an rund 7.000 Soldaten.', 'Getestet wurden LSD, das Halluzinogen BZ und Nervengifte. Viele Soldaten erfuhren nie genau, was sie bekommen hatten. Die Veteranenbehörde erkennt heute Folgeschäden an.', '', '', '', 'en', 'https://www.publichealth.va.gov/exposures/edgewood-aberdeen/', 'US-Veteranenbehörde', '1955-01-01'::date, '1975-12-31'::date, '1955 bis 1975', 'Edgewood Arsenal', 39.418, -76.295, 'belegt', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 490),
  ('guatemala-versuche', 'energie', 'Medizin im Verborgenen', 'analyse', 'Die Syphilis-Versuche in Guatemala', 'US-Ärzte steckten 1946 bis 1948 Häftlinge und Kranke gezielt mit Syphilis an.', 'Die Versuche kamen erst 2010 ans Licht. Präsident Obama entschuldigte sich, eine Kommission legte 2011 den Bericht vor.', '', '', '', 'en', 'https://bioethicsarchive.georgetown.edu/pcsbi/node/654.html', 'Bioethik-Kommission des US-Präsidenten', '1946-01-01'::date, '1948-12-31'::date, '1946 bis 1948', 'Guatemala-Stadt', 14.6349, -90.5069, 'belegt', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 500),
  ('tuskegee-nara', 'energie', 'Medizin im Verborgenen', 'bild', 'Tuskegee in den Originalakten', 'Die Akten des Nationalarchivs zur Studie, in der kranke Männer 40 Jahre unbehandelt blieben.', '', '', '', '', 'en', 'https://www.archives.gov/atlanta/highlights/tuskegee', 'US-Nationalarchiv', '1932-01-01'::date, '1972-11-16'::date, '1932 bis 1972', 'Tuskegee', 32.4241, -85.6916, 'belegt', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 510),
  ('rki-protokolle-voll', 'energie', 'Medizin im Verborgenen', 'dokument', 'Die Protokolle des Corona-Krisenstabs', 'Alle Sitzungsprotokolle des RKI-Krisenstabs, seit 2024 vollständig vom Institut veröffentlicht.', 'Erst nach einer Klage auf Herausgabe gab das RKI die Protokolle frei, zuerst geschwärzt, dann offen. Sie zeigen, wo Fachleute anders dachten als die Politik entschied.', 'Das RKI betont, die Protokolle zeigten Diskussionen, keine geheimen Beschlüsse.', '', '', 'de', 'https://www.rki.de/DE/Themen/Infektionskrankheiten/Infektionskrankheiten-A-Z/C/COVID-19-Pandemie/Protokolle/COVID-19-Krisenstabsprotokolle.html', 'Robert Koch-Institut', '2020-01-06'::date, '2023-07-07'::date, '2020 bis 2023', 'Robert Koch-Institut, Berlin', 52.5413, 13.3478, 'umstritten', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 520),
  ('fauci-mails', 'energie', 'Medizin im Verborgenen', 'nachricht', 'Die E-Mails von Anthony Fauci', 'Über 3.000 Seiten E-Mails des US-Gesundheitsberaters aus dem Jahr 2020, per Anfrage freigeklagt.', 'Die Mails zeigen frühe Gespräche über die Herkunft des Virus und die Abstimmung unter Forschern. Sie wurden 2021 von BuzzFeed News veröffentlicht.', 'Aus den Mails lassen sich Zweifel lesen, aber kein Beweis für einen Laborursprung oder eine Vertuschung.', '', '', 'en', 'https://www.documentcloud.org/documents/20793561-leopold-nih-foia-anthony-fauci-emails', 'BuzzFeed News, über DocumentCloud', '2020-01-01'::date, '2020-06-30'::date, 'Januar bis Juni 2020', 'Bethesda', 39.0003, -77.1043, 'umstritten', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 530),
  ('reich-buecher', 'energie', 'Verbotene Forschung', 'analyse', 'Wilhelm Reich: verbrannte Bücher in Amerika', '1956 ließ die US-Gesundheitsbehörde die Schriften des Psychoanalytikers verbrennen.', 'Reich behauptete eine Lebensenergie namens Orgon und baute Kästen, die heilen sollten. Die Behörde verbot sie und ließ sechs Tonnen seiner Bücher verbrennen. Reich starb 1957 in Haft.', 'Für das Orgon gibt es bis heute keinen wissenschaftlichen Nachweis. Die Bücherverbrennung gilt dennoch als schwerer Eingriff in die Freiheit.', '', '', 'de', 'https://de.wikipedia.org/wiki/Wilhelm_Reich', 'Wikipedia', '1956-08-23'::date, NULL, '1956', 'New York', 40.7128, -74.006, 'belegt', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 540),
  ('bilderberg-2025', 'vorhang', 'Netzwerke der Macht', 'dokument', 'Wer 2025 bei Bilderberg saß', 'Die offizielle Teilnehmerliste der Konferenz in Stockholm.', 'Bilderberg veröffentlicht seit 2010 Teilnehmer und Themen, aber keine Inhalte der Gespräche. Es gibt keine Beschlüsse und keine Protokolle nach außen.', 'Dass dort Weltpolitik beschlossen wird, ist nicht belegt. Belegt ist, dass Mächtige aus Politik, Wirtschaft und Medien vertraulich zusammensitzen.', '', '', 'en', 'https://www.bilderbergmeetings.org/meetings/meeting-2025/participants-2025', 'Bilderberg Meetings', '2025-06-12'::date, '2025-06-15'::date, 'Juni 2025', 'Stockholm', 59.3293, 18.0686, 'belegt', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 550),
  ('lobbyregister', 'vorhang', 'Netzwerke der Macht', 'archiv', 'Das Lobbyregister des Bundestags', 'Wer in Berlin Einfluss nimmt, mit Geld, Auftraggebern und Zielen.', '', '', '', '', 'de', 'https://www.lobbyregister.bundestag.de/', 'Deutscher Bundestag', NULL, NULL, 'seit 2022', 'Berlin', 52.5186, 13.3762, 'belegt', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 560),
  ('eu-transparenz', 'vorhang', 'Netzwerke der Macht', 'archiv', 'Das Transparenzregister der EU', 'Die Lobbyisten in Brüssel und ihre Treffen mit der Kommission.', '', '', '', '', 'en', 'https://transparency-register.europa.eu/', 'Europäische Union', NULL, NULL, '', 'Brüssel', 50.8437, 4.3826, 'belegt', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 570),
  ('opensecrets', 'vorhang', 'Netzwerke der Macht', 'archiv', 'Geld in der US-Politik', 'Spenden, Lobby-Ausgaben und Vermögen von Politikern in den USA.', '', '', '', '', 'en', 'https://www.opensecrets.org/', 'OpenSecrets', NULL, NULL, '', 'Washington', 38.8977, -77.0365, 'belegt', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 580),
  ('uber-files', 'vorhang', 'Netzwerke der Macht', 'nachricht', 'Die Uber Files', 'Interne Nachrichten, wie Uber Politiker in Europa umwarb.', '', '', '', '', 'en', 'https://www.icij.org/investigations/uber-files/', 'ICIJ', '2022-07-10'::date, NULL, 'Juli 2022', NULL, NULL, NULL, 'belegt', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 590),
  ('p2-loge', 'vorhang', 'Logen und Zirkel', 'archiv', 'Die Loge P2', 'Die Untersuchung des italienischen Parlaments zur geheimen Loge Propaganda Due.', '1981 fand die Polizei eine Liste mit fast tausend Mitgliedern: Minister, Generäle, Geheimdienstchefs, Bankiers. Die Kommission sah in P2 ein verdecktes Machtnetz. Der Grand Orient von Italien hatte die Loge schon 1976 suspendiert.', 'Die P2 handelte gegen die Regeln ihres eigenen Logenverbands. Für die reguläre Freimaurerei belegt der Fall kein solches Netz.', '', '', 'it', 'https://www.camera.it/leg17/1307', 'Italienische Abgeordnetenkammer', '1981-03-17'::date, NULL, '1981 bis 1984', 'Rom', 41.8992, 12.4731, 'belegt', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 600),
  ('vdl-sms', 'vorhang', 'SMS und Absprachen', 'nachricht', 'Die SMS zwischen von der Leyen und Pfizer', 'Das EU-Gericht entschied 2025: Die Kommission durfte die Herausgabe nicht einfach verweigern.', 'Eine Journalistin der New York Times verlangte die Nachrichten, mit denen der größte Impfstoffkauf der EU vorbereitet wurde. Die Kommission erklärte, sie habe sie nicht. Das Gericht urteilte im Mai 2025, diese Begründung reiche nicht.', 'Den Inhalt der SMS kennt bis heute niemand öffentlich. Das Urteil sagt nichts über Absprachen, nur über die Pflicht zur Auskunft.', '', '', 'de', 'https://curia.europa.eu/juris/documents.jsf?num=T-36/23', 'Gericht der Europäischen Union', '2025-05-14'::date, NULL, '14. Mai 2025', 'Luxemburg', 49.62, 6.143, 'belegt', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 610),
  ('clinton-mails', 'vorhang', 'SMS und Absprachen', 'nachricht', 'Die E-Mails von Hillary Clinton', 'Die über einen privaten Server geschickten Mails der Außenministerin, vom Ministerium freigegeben.', 'Das Außenministerium gab die Mails nach Klagen frei. WikiLeaks machte sie durchsuchbar. Das FBI fand 2016 Nachlässigkeit, aber keinen Grund für eine Anklage.', '', '', '', 'en', 'https://wikileaks.org/clinton-emails/', 'US-Außenministerium, durchsuchbar bei WikiLeaks', '2009-01-21'::date, '2013-02-01'::date, '2009 bis 2013', 'Außenministerium, Washington', 38.8946, -77.0484, 'belegt', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 620),
  ('condor-akten', 'vorhang', 'Staatsstreiche', 'archiv', 'Operation Condor', 'Die Zusammenarbeit der Militärdiktaturen Südamerikas bei Mord und Verschleppung, und was Washington wusste.', '', '', '', '', 'en', 'https://nsarchive.gwu.edu/project/southern-cone-documentation-project', 'National Security Archive', '1975-11-25'::date, '1983-12-31'::date, '1975 bis 1983', 'Santiago de Chile', -33.4489, -70.6693, 'belegt', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 630),
  ('frus', 'vorhang', 'Staatsstreiche', 'archiv', 'Die Geheimdiplomatie der USA', 'Die amtliche Aktenedition des Außenministeriums, mit vielen einst geheimen Papieren zu Putschen.', '', '', '', '', 'en', 'https://history.state.gov/historicaldocuments', 'US-Außenministerium', NULL, NULL, '', NULL, NULL, NULL, 'belegt', '[{"titel": "Lesesaal des Außenministeriums", "url": "https://foia.state.gov/"}]'::jsonb, '[]'::jsonb, '[]'::jsonb, 640),
  ('blue-book', 'ursprung', 'UFO-Akten', 'archiv', 'Projekt Blue Book', 'Die Akten der US-Luftwaffe zu über 12.000 Sichtungen von 1947 bis 1969.', 'Die meisten Sichtungen ließen sich erklären, 701 blieben ungeklärt. Das Nationalarchiv stellt die Akten auf Mikrofilm bereit.', '', '', '', 'en', 'https://www.archives.gov/research/military/air-force/ufos', 'US-Nationalarchiv', '1947-06-24'::date, '1969-12-17'::date, '1947 bis 1969', 'Wright-Patterson, Ohio', 39.8261, -84.0483, 'belegt', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 650),
  ('cia-ufos', 'ursprung', 'UFO-Akten', 'archiv', 'Die UFO-Sammlung der CIA', 'Freigegebene Papiere der CIA über unbekannte Flugobjekte.', '', '', '', '', 'en', 'https://www.cia.gov/readingroom/collection/ufos-fact-or-fiction', 'CIA', NULL, NULL, '', 'CIA-Zentrale, Langley', 38.9516, -77.1467, 'belegt', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 660),
  ('majestic-12', 'ursprung', 'UFO-Akten', 'dokument', 'Majestic 12: das falsche Geheimpapier', 'Das angebliche Gremium zur Bergung von Außerirdischen. Das FBI stempelte die Akte selbst als gefälscht.', 'Die Papiere tauchten 1984 auf und sollen ein Geheimgremium von 1947 belegen. Das FBI fragte bei der Luftwaffe nach. Deren Ermittler antworteten, ein solches Gremium habe es nie gegeben und das Dokument sei gefälscht.', 'Anhänger verweisen auf echte Namen und Details. Schrift, Datumsformate und Unterschriften passen aber nicht zu echten Akten jener Zeit.', '', '', 'en', 'https://vault.fbi.gov/Majestic%2012', 'FBI', '1947-09-24'::date, NULL, 'angeblich 1947, aufgetaucht 1984', NULL, NULL, NULL, 'widerlegt', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 670),
  ('philadelphia', 'ursprung', 'UFO-Akten', 'analyse', 'Das Philadelphia-Experiment', 'Ein Schiff soll 1943 unsichtbar geworden sein. Was die Marine dazu sagt.', 'Die Geschichte stammt aus Briefen von 1955. Die Marine nennt sie erfunden und verweist auf die Logbücher des Schiffes.', '', '', '', 'en', 'https://www.history.navy.mil/research/library/online-reading-room/title-list-alphabetically/p/philadelphia-experiment.html', 'Marinegeschichte der USA', '1943-10-28'::date, NULL, 'angeblich 1943', 'Philadelphia', 39.895, -75.18, 'widerlegt', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 680),
  ('qumran-rollen', 'ursprung', 'Alte Schriften', 'bild', 'Die Schriftrollen vom Toten Meer', 'Die Rollen von Qumran in hochaufgelösten Bildern, Stück für Stück.', 'Die über 2.000 Jahre alten Texte enthalten die ältesten bekannten Handschriften der Bibel und Schriften einer jüdischen Gemeinschaft. Jahrzehntelang hatten nur wenige Forscher Zugang.', '', '', '', 'he', 'https://www.deadseascrolls.org.il/', 'Israelische Altertümerbehörde', NULL, NULL, 'etwa 250 v. Chr. bis 70 n. Chr.', 'Qumran', 31.7414, 35.4592, 'belegt', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 690),
  ('ahnenerbe', 'ursprung', 'Alte Schriften', 'archiv', 'Das Ahnenerbe der SS', 'Die Akten der Forschungsstelle, die Beweise für eine arische Urgeschichte suchte, im Bundesarchiv.', 'Das Ahnenerbe schickte Expeditionen nach Tibet und ins Eis des Nordens und war an Menschenversuchen beteiligt. Im Bundesarchiv nach dem Bestand "NS 21" suchen.', 'Die gesuchten Beweise für eine arische Urheimat fanden sich nicht. Die Forschung diente der Ideologie.', '', '', 'de', 'https://invenio.bundesarchiv.de/', 'Bundesarchiv', '1935-07-01'::date, '1945-05-08'::date, '1935 bis 1945', 'Berlin-Dahlem', 52.456, 13.29, 'belegt', '[]'::jsonb, '[]'::jsonb, '[]'::jsonb, 700)
ON CONFLICT (id) DO UPDATE SET world = EXCLUDED.world, section = EXCLUDED.section,
  kind = EXCLUDED.kind, title = EXCLUDED.title, summary = EXCLUDED.summary,
  analysis = EXCLUDED.analysis, counter = EXCLUDED.counter, framing = EXCLUDED.framing,
  excerpt = EXCLUDED.excerpt, lang = EXCLUDED.lang, url = EXCLUDED.url, origin = EXCLUDED.origin,
  date_from = EXCLUDED.date_from, date_to = EXCLUDED.date_to, date_text = EXCLUDED.date_text,
  place_name = EXCLUDED.place_name, place_lat = EXCLUDED.place_lat, place_lng = EXCLUDED.place_lng,
  evidence = EXCLUDED.evidence, sources = EXCLUDED.sources, versions = EXCLUDED.versions,
  sort = EXCLUDED.sort, updated_at = now();

INSERT INTO public.tresor_entry_people (entry_id, person_id, role) VALUES
  ('epstein-bibliothek', 'epstein', 'Hauptperson'),
  ('epstein-bibliothek', 'maxwell', 'Hauptperson'),
  ('epstein-datenpakete', 'epstein', 'Hauptperson'),
  ('epstein-erste-phase', 'epstein', 'Hauptperson'),
  ('epstein-video', 'epstein', 'Hauptperson'),
  ('epstein-tod-bericht', 'epstein', 'Hauptperson'),
  ('epstein-abkommen', 'acosta', 'Staatsanwalt'),
  ('epstein-abkommen', 'epstein', 'Beschuldigter'),
  ('epstein-florida-2006', 'epstein', 'Beschuldigter'),
  ('epstein-anklage-2019', 'epstein', 'Angeklagter'),
  ('epstein-maxwell-prozess', 'maxwell', 'Angeklagte'),
  ('epstein-maxwell-befragung', 'maxwell', 'Befragte'),
  ('epstein-zivilklage-2015', 'maxwell', 'Beklagte'),
  ('epstein-jpmorgan', 'jpmorgan', 'Beklagte'),
  ('epstein-jpmorgan', 'staley', 'genannt'),
  ('epstein-jpmorgan', 'epstein', 'Kunde'),
  ('epstein-fbi', 'epstein', 'Hauptperson'),
  ('epstein-kongress', 'epstein', 'Hauptperson'),
  ('northwoods-original', 'lemnitzer', 'Unterzeichner'),
  ('cointelpro-church', 'hoover', 'Verantwortlicher'),
  ('iran-contra-walsh', 'north', 'Organisator'),
  ('iran-contra-walsh', 'poindexter', 'Vorgesetzter'),
  ('snowden-dokumente', 'snowden', 'Quelle'),
  ('wirecard-kpmg', 'braun', 'Vorstandschef'),
  ('wirecard-kpmg', 'marsalek', 'Vorstand'),
  ('mkultra-rockefeller', 'gottlieb', 'Leiter'),
  ('mkultra-rockefeller', 'helms', 'Direktor'),
  ('vdl-sms', 'vdleyen', 'Absenderin')
ON CONFLICT (entry_id, person_id) DO UPDATE SET role = EXCLUDED.role;

INSERT INTO public.tresor_links (from_id, to_id, kind, evidence, evidence_url) VALUES
  ('epstein', 'maxwell', 'Vertraute und Mittäterin', 'Urteil im Strafverfahren gegen Maxwell, New York 2021', 'https://www.justice.gov/epstein/doj-disclosures/court-records-united-states-v-maxwell-no-120-cr-00330-sdny-2020'),
  ('acosta', 'epstein', 'Nichtverfolgungsabkommen 2007', 'Bericht der Berufsaufsicht des US-Justizministeriums 2020', 'https://www.justice.gov/opr/page/file/1336471/download'),
  ('jpmorgan', 'epstein', 'Bankkunde 1998 bis 2013', 'Klage der US-Jungferninseln gegen JPMorgan, Vergleich 2023', 'https://www.justice.gov/epstein/doj-disclosures/court-records-government-united-states-virgin-islands-v-jpmorgan-chase-bank-na-no-122-cv-10904-sdny-2022'),
  ('staley', 'epstein', 'Betreuer als Bankkunde', 'Klage der US-Jungferninseln gegen JPMorgan', 'https://www.justice.gov/epstein/doj-disclosures/court-records-government-united-states-virgin-islands-v-jpmorgan-chase-bank-na-no-122-cv-10904-sdny-2022'),
  ('staley', 'jpmorgan', 'Manager der Bank', 'Klage der US-Jungferninseln gegen JPMorgan', 'https://www.justice.gov/epstein/doj-disclosures/court-records-government-united-states-virgin-islands-v-jpmorgan-chase-bank-na-no-122-cv-10904-sdny-2022'),
  ('helms', 'gottlieb', 'Vorgesetzter bei MKUltra', 'Bericht der Rockefeller-Kommission 1975', 'https://www.fordlibrarymuseum.gov/library/document/0005/1561495.pdf'),
  ('poindexter', 'north', 'Vorgesetzter in der Iran-Contra-Affäre', 'Abschlussbericht des Sonderermittlers Walsh 1993', 'https://irp.fas.org/offdocs/walsh/'),
  ('braun', 'marsalek', 'gemeinsam im Vorstand von Wirecard', 'Abschlussbericht des Wirecard-Untersuchungsausschusses 2021', 'https://dserver.bundestag.de/btd/19/309/1930900.pdf')
ON CONFLICT (from_id, to_id, kind) DO UPDATE SET evidence = EXCLUDED.evidence,
  evidence_url = EXCLUDED.evidence_url;
