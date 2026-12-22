-- v350: Tresor, person dossiers. Adds the dossier columns to tresor_people,
-- a period to tresor_links and fill functions for the following migrations
-- (v351 to v359). Runs again on every push, so everything can be repeated.
--
-- Format of the new columns (read by the dossier screen):
--   tresor_people.life         text   life dates, e.g. '1917–1963', '* 1961',
--                                     for organisations 'gegründet 1947'; may be ''.
--   tresor_people.bio          text   German biography, paragraphs separated by
--                                     a blank line (\n\n); may be ''.
--   tresor_people.roles        jsonb  roles over time, oldest first:
--                                     [{"von":"1961","bis":"1963","rolle":"Präsident der Vereinigten Staaten"}]
--                                     von / bis are years as text, '' when unknown or still ongoing.
--   tresor_people.quotes       jsonb  documented quotations:
--                                     [{"de":"German text","original":"text as spoken or written",
--                                       "sprache":"en","quelle":"where it was said, with date",
--                                       "url":"https://...","datum":"1961"}]
--                                     For German originals "de" = "original" and "sprache" = "de".
--                                     "original" and "sprache" are '' when the source documents only
--                                     the German wording. "url" is the Wikiquote page that names the source.
--   tresor_people.photo_url    text   free photo (Wikimedia Commons, 500 px) or ''.
--   tresor_people.photo_credit text   credit line, never empty when there is a photo.
--   tresor_people.photo_page   text   Commons page of the photo with its licence.
--   tresor_people.bio_sources  jsonb  [{"titel":"Wikipedia: ...","url":"https://...","lizenz":"CC BY-SA 4.0"}]
--                                     "lizenz" only where the text is taken over.
--   tresor_people.wikidata     text   Wikidata item, e.g. 'Q9696', or ''.
--   tresor_people.dossier      boolean false = private person or victim: show only
--                                     name, role and summary, no dossier.
--   tresor_links.period        text   date or period of the connection, e.g. '1960',
--                                     '1966–1973' or '' when unknown.
--   tresor_links.evidence      text   title of the source (unchanged column).
--   tresor_links.evidence_url  text   checked https address of the source (unchanged column).
--   tresor_links.kind          text   German kind of connection, read from from_id to to_id,
--                                     e.g. 'Mitglied der Partei', 'Nachfolger als Bundeskanzler'.
--
-- The fill functions run with the rights of the caller (the migration), never
-- for app users: EXECUTE is revoked from anon and authenticated.

ALTER TABLE public.tresor_people ADD COLUMN IF NOT EXISTS life text NOT NULL DEFAULT '';
ALTER TABLE public.tresor_people ADD COLUMN IF NOT EXISTS bio text NOT NULL DEFAULT '';
ALTER TABLE public.tresor_people ADD COLUMN IF NOT EXISTS roles jsonb NOT NULL DEFAULT '[]'::jsonb;
ALTER TABLE public.tresor_people ADD COLUMN IF NOT EXISTS quotes jsonb NOT NULL DEFAULT '[]'::jsonb;
ALTER TABLE public.tresor_people ADD COLUMN IF NOT EXISTS photo_url text NOT NULL DEFAULT '';
ALTER TABLE public.tresor_people ADD COLUMN IF NOT EXISTS photo_credit text NOT NULL DEFAULT '';
ALTER TABLE public.tresor_people ADD COLUMN IF NOT EXISTS photo_page text NOT NULL DEFAULT '';
ALTER TABLE public.tresor_people ADD COLUMN IF NOT EXISTS bio_sources jsonb NOT NULL DEFAULT '[]'::jsonb;
ALTER TABLE public.tresor_people ADD COLUMN IF NOT EXISTS wikidata text NOT NULL DEFAULT '';
ALTER TABLE public.tresor_people ADD COLUMN IF NOT EXISTS dossier boolean NOT NULL DEFAULT true;
ALTER TABLE public.tresor_links ADD COLUMN IF NOT EXISTS period text NOT NULL DEFAULT '';

DO $$ BEGIN
  ALTER TABLE public.tresor_people ADD CONSTRAINT tresor_people_photo_check
    CHECK (photo_url = '' OR (photo_url ~ '^https://upload\.wikimedia\.org/' AND photo_credit <> ''));
EXCEPTION WHEN duplicate_object THEN NULL; END $$;
DO $$ BEGIN
  ALTER TABLE public.tresor_people ADD CONSTRAINT tresor_people_lists_check
    CHECK (jsonb_typeof(roles) = 'array' AND jsonb_typeof(quotes) = 'array' AND jsonb_typeof(bio_sources) = 'array');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

-- Fills new people and the dossier fields of all people. Name, role and
-- summary of a person that already exists stay as they are.
CREATE OR REPLACE FUNCTION public.tresor_fill_people(p_rows jsonb) RETURNS integer
LANGUAGE plpgsql SET search_path = '' AS $$
DECLARE n integer;
BEGIN
  INSERT INTO public.tresor_people AS t (id, name, kind, role, summary, life, bio, roles,
    photo_url, photo_credit, photo_page, bio_sources, wikidata, dossier)
  SELECT r.id, COALESCE(r.name, r.id), COALESCE(r.kind, 'person'), COALESCE(r.role, ''), COALESCE(r.summary, ''),
         COALESCE(r.life, ''), COALESCE(r.bio, ''), COALESCE(r.roles, '[]'::jsonb), COALESCE(r.photo_url, ''),
         COALESCE(r.photo_credit, ''), COALESCE(r.photo_page, ''), COALESCE(r.bio_sources, '[]'::jsonb),
         COALESCE(r.wikidata, ''), COALESCE(r.dossier, true)
  FROM jsonb_to_recordset(p_rows) AS r(id text, name text, kind text, role text, summary text, life text,
    bio text, roles jsonb, photo_url text, photo_credit text, photo_page text, bio_sources jsonb,
    wikidata text, dossier boolean)
  WHERE r.name IS NOT NULL OR EXISTS (SELECT 1 FROM public.tresor_people x WHERE x.id = r.id)
  ON CONFLICT (id) DO UPDATE SET life = EXCLUDED.life, bio = EXCLUDED.bio, roles = EXCLUDED.roles,
    photo_url = EXCLUDED.photo_url, photo_credit = EXCLUDED.photo_credit, photo_page = EXCLUDED.photo_page,
    bio_sources = EXCLUDED.bio_sources, wikidata = EXCLUDED.wikidata, dossier = EXCLUDED.dossier
  WHERE (t.life, t.bio, t.roles, t.photo_url, t.photo_credit, t.photo_page, t.bio_sources, t.wikidata, t.dossier)
    IS DISTINCT FROM (EXCLUDED.life, EXCLUDED.bio, EXCLUDED.roles, EXCLUDED.photo_url, EXCLUDED.photo_credit,
      EXCLUDED.photo_page, EXCLUDED.bio_sources, EXCLUDED.wikidata, EXCLUDED.dossier);
  GET DIAGNOSTICS n = ROW_COUNT;
  RETURN n;
END $$;
REVOKE ALL ON FUNCTION public.tresor_fill_people(jsonb) FROM PUBLIC, anon, authenticated;

-- Sets the quotations of people that exist.
CREATE OR REPLACE FUNCTION public.tresor_fill_quotes(p_rows jsonb) RETURNS integer
LANGUAGE plpgsql SET search_path = '' AS $$
DECLARE n integer;
BEGIN
  UPDATE public.tresor_people t SET quotes = r.quotes
  FROM jsonb_to_recordset(p_rows) AS r(id text, quotes jsonb)
  WHERE t.id = r.id AND jsonb_typeof(r.quotes) = 'array' AND t.quotes IS DISTINCT FROM r.quotes;
  GET DIAGNOSTICS n = ROW_COUNT;
  RETURN n;
END $$;
REVOKE ALL ON FUNCTION public.tresor_fill_quotes(jsonb) FROM PUBLIC, anon, authenticated;

-- Links people to the files they appear in. Existing roles stay.
CREATE OR REPLACE FUNCTION public.tresor_fill_entry_people(p_rows jsonb) RETURNS integer
LANGUAGE plpgsql SET search_path = '' AS $$
DECLARE n integer;
BEGIN
  INSERT INTO public.tresor_entry_people (entry_id, person_id, role)
  SELECT r.e, r.p, COALESCE(r.r, '')
  FROM jsonb_to_recordset(p_rows) AS r(e text, p text, r text)
  JOIN public.tresor_entries en ON en.id = r.e
  JOIN public.tresor_people pe ON pe.id = r.p
  ON CONFLICT (entry_id, person_id) DO NOTHING;
  GET DIAGNOSTICS n = ROW_COUNT;
  RETURN n;
END $$;
REVOKE ALL ON FUNCTION public.tresor_fill_entry_people(jsonb) FROM PUBLIC, anon, authenticated;

-- Adds documented connections. Both people must exist, the proof is a https address.
CREATE OR REPLACE FUNCTION public.tresor_fill_links(p_rows jsonb) RETURNS integer
LANGUAGE plpgsql SET search_path = '' AS $$
DECLARE n integer;
BEGIN
  INSERT INTO public.tresor_links AS t (from_id, to_id, kind, evidence, evidence_url, period)
  SELECT r.f, r.t, r.k, r.q, r.u, COALESCE(r.d, '')
  FROM jsonb_to_recordset(p_rows) AS r(f text, t text, k text, q text, u text, d text)
  JOIN public.tresor_people a ON a.id = r.f
  JOIN public.tresor_people b ON b.id = r.t
  WHERE r.f <> r.t AND r.u ~ '^https://' AND COALESCE(r.q, '') <> ''
  ON CONFLICT (from_id, to_id, kind) DO UPDATE SET evidence = EXCLUDED.evidence,
    evidence_url = EXCLUDED.evidence_url, period = EXCLUDED.period
  WHERE (t.evidence, t.evidence_url, t.period) IS DISTINCT FROM (EXCLUDED.evidence, EXCLUDED.evidence_url, EXCLUDED.period);
  GET DIAGNOSTICS n = ROW_COUNT;
  RETURN n;
END $$;
REVOKE ALL ON FUNCTION public.tresor_fill_links(jsonb) FROM PUBLIC, anon, authenticated;

