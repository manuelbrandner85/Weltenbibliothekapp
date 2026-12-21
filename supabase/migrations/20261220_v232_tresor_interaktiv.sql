-- v232: Tresor interactive. Pinboards to investigate alone or together, a
-- chat of the Tresor, following topics with a notice on new entries, cases
-- to solve, a full text search with excerpts, versions of blackened files, a
-- transcript to read along and places for the map.
-- Idempotent, runs again on every push, always after v231.
--
--  1. Tables: pinboards with items and threads, follows, chat, cases.
--  2. Who may read, who may write (RLS). Everything needs tresor_allowed().
--  3. Functions: full text search, names on chat and boards, notices.
--  4. Content: media and transcript column, versions, full texts, places,
--     new entries, people, links and the cases.

-- ── 1. Tables ───────────────────────────────────────────────────────────
ALTER TABLE public.tresor_entries ADD COLUMN IF NOT EXISTS media_url text;
DO $$ BEGIN
  ALTER TABLE public.tresor_entries ADD CONSTRAINT tresor_entries_media_https
    CHECK (media_url IS NULL OR media_url ~ '^https://');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

CREATE TABLE IF NOT EXISTS public.tresor_boards (
  id         uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  owner      uuid NOT NULL DEFAULT public.my_profile_id() REFERENCES public.profiles(id) ON DELETE CASCADE,
  owner_name text NOT NULL DEFAULT '',
  title      text NOT NULL CHECK (length(btrim(title)) BETWEEN 1 AND 80),
  shared     boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS tresor_boards_owner_idx ON public.tresor_boards (owner);

CREATE TABLE IF NOT EXISTS public.tresor_board_items (
  id         uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  board_id   uuid NOT NULL REFERENCES public.tresor_boards(id) ON DELETE CASCADE,
  kind       text NOT NULL CHECK (kind IN ('akte', 'person', 'bild', 'notiz')),
  ref        text NOT NULL DEFAULT '',
  body       text NOT NULL DEFAULT '' CHECK (length(body) <= 1000),
  x          double precision NOT NULL DEFAULT 40 CHECK (x BETWEEN 0 AND 4000),
  y          double precision NOT NULL DEFAULT 40 CHECK (y BETWEEN 0 AND 4000),
  created_by uuid DEFAULT public.my_profile_id() REFERENCES public.profiles(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  CHECK (kind <> 'bild' OR ref ~ '^https://')
);
CREATE INDEX IF NOT EXISTS tresor_board_items_board_idx ON public.tresor_board_items (board_id);

-- Pictures only from trusted places, so a shared board cannot carry a
-- tracking address. Same list as tresorBildErlaubt in the app.
ALTER TABLE public.tresor_board_items DROP CONSTRAINT IF EXISTS tresor_board_items_bild_host;
ALTER TABLE public.tresor_board_items ADD CONSTRAINT tresor_board_items_bild_host CHECK (
  kind <> 'bild' OR ref ~ '^https://(upload\.wikimedia\.org|commons\.wikimedia\.org|weltenbibliothek-web\.pages\.dev|ia[0-9]+\.us\.archive\.org|archive\.org/(download|services/img)|adtviduaftdquvfjpojb\.supabase\.co/storage/v1/object/public)/[^[:space:]@]*$'
) NOT VALID;

CREATE TABLE IF NOT EXISTS public.tresor_board_threads (
  id         uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  board_id   uuid NOT NULL REFERENCES public.tresor_boards(id) ON DELETE CASCADE,
  from_item  uuid NOT NULL REFERENCES public.tresor_board_items(id) ON DELETE CASCADE,
  to_item    uuid NOT NULL REFERENCES public.tresor_board_items(id) ON DELETE CASCADE,
  label      text NOT NULL DEFAULT '' CHECK (length(label) <= 120),
  created_by uuid DEFAULT public.my_profile_id() REFERENCES public.profiles(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  CHECK (from_item <> to_item)
);
CREATE INDEX IF NOT EXISTS tresor_board_threads_board_idx ON public.tresor_board_threads (board_id);

-- What a person follows: 'alles', 'welt:<world>' or 'rubrik:<section>'.
CREATE TABLE IF NOT EXISTS public.tresor_follows (
  user_id    uuid NOT NULL DEFAULT public.my_profile_id() REFERENCES public.profiles(id) ON DELETE CASCADE,
  topic      text NOT NULL CHECK (topic = 'alles' OR topic ~ '^(welt|rubrik):.{1,80}$'),
  created_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (user_id, topic)
);

CREATE TABLE IF NOT EXISTS public.tresor_chat (
  id          bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  author      uuid NOT NULL DEFAULT public.my_profile_id() REFERENCES public.profiles(id) ON DELETE CASCADE,
  author_name text NOT NULL DEFAULT '',
  body        text NOT NULL CHECK (length(btrim(body)) BETWEEN 1 AND 2000),
  entry_id    text REFERENCES public.tresor_entries(id) ON DELETE SET NULL,
  created_at  timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS tresor_chat_time_idx ON public.tresor_chat (created_at DESC);

-- A guided investigation. steps: [{frage, antworten[], richtig, erklaerung, akte}].
CREATE TABLE IF NOT EXISTS public.tresor_cases (
  id       text PRIMARY KEY,
  world    text NOT NULL CHECK (world IN ('materie', 'energie', 'vorhang', 'ursprung')),
  title    text NOT NULL,
  intro    text NOT NULL,
  steps    jsonb NOT NULL CHECK (jsonb_typeof(steps) = 'array'),
  solution text NOT NULL,
  proof    text NOT NULL REFERENCES public.tresor_entries(id) ON DELETE CASCADE,
  points   integer NOT NULL DEFAULT 50 CHECK (points BETWEEN 10 AND 100),
  sort     integer NOT NULL DEFAULT 0
);

-- ── 2. Who may read, who may write ────────────────────────────────────────
-- Open for the person asking: own board, or a shared one, and Tresor access.
CREATE OR REPLACE FUNCTION public.tresor_board_open(p_board uuid) RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT public.tresor_allowed() AND EXISTS (
    SELECT 1 FROM public.tresor_boards b
    WHERE b.id = p_board AND (b.owner = public.my_profile_id() OR b.shared))
$$;
REVOKE ALL ON FUNCTION public.tresor_board_open(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.tresor_board_open(uuid) TO authenticated, service_role;

DO $$
DECLARE t text; r record;
BEGIN
  FOREACH t IN ARRAY ARRAY['tresor_boards', 'tresor_board_items', 'tresor_board_threads',
                           'tresor_follows', 'tresor_chat', 'tresor_cases'] LOOP
    EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY', t);
    FOR r IN SELECT policyname FROM pg_policies WHERE schemaname = 'public' AND tablename = t LOOP
      EXECUTE format('DROP POLICY %I ON public.%I', r.policyname, t);
    END LOOP;
    EXECUTE format('REVOKE ALL ON public.%I FROM anon', t);
    EXECUTE format('GRANT ALL ON public.%I TO service_role', t);
    EXECUTE format('GRANT SELECT, INSERT, UPDATE, DELETE ON public.%I TO authenticated', t);
  END LOOP;
END $$;

CREATE POLICY tresor_boards_read ON public.tresor_boards FOR SELECT TO authenticated
  USING (public.tresor_allowed() AND (owner = public.my_profile_id() OR shared));
CREATE POLICY tresor_boards_add ON public.tresor_boards FOR INSERT TO authenticated
  WITH CHECK (public.tresor_allowed() AND owner = public.my_profile_id());
CREATE POLICY tresor_boards_change ON public.tresor_boards FOR UPDATE TO authenticated
  USING (public.tresor_allowed() AND owner = public.my_profile_id())
  WITH CHECK (public.tresor_allowed() AND owner = public.my_profile_id());
CREATE POLICY tresor_boards_remove ON public.tresor_boards FOR DELETE TO authenticated
  USING (public.tresor_allowed() AND (owner = public.my_profile_id() OR public.tresor_is_root()));

CREATE POLICY tresor_board_items_all ON public.tresor_board_items FOR ALL TO authenticated
  USING (public.tresor_board_open(board_id)) WITH CHECK (public.tresor_board_open(board_id));
CREATE POLICY tresor_board_threads_all ON public.tresor_board_threads FOR ALL TO authenticated
  USING (public.tresor_board_open(board_id)) WITH CHECK (public.tresor_board_open(board_id));

CREATE POLICY tresor_follows_own ON public.tresor_follows FOR ALL TO authenticated
  USING (public.tresor_allowed() AND user_id = public.my_profile_id())
  WITH CHECK (public.tresor_allowed() AND user_id = public.my_profile_id());

CREATE POLICY tresor_chat_read ON public.tresor_chat FOR SELECT TO authenticated
  USING (public.tresor_allowed());
CREATE POLICY tresor_chat_add ON public.tresor_chat FOR INSERT TO authenticated
  WITH CHECK (public.tresor_allowed() AND author = public.my_profile_id());
CREATE POLICY tresor_chat_remove ON public.tresor_chat FOR DELETE TO authenticated
  USING (public.tresor_allowed() AND (author = public.my_profile_id() OR public.tresor_is_root()));

CREATE POLICY tresor_cases_read ON public.tresor_cases FOR SELECT TO authenticated
  USING (public.tresor_allowed());
CREATE POLICY tresor_cases_write ON public.tresor_cases FOR ALL TO authenticated
  USING (public.tresor_is_root()) WITH CHECK (public.tresor_is_root());

-- Chat and shared boards update live for everybody looking.
DO $$
DECLARE t text;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_publication WHERE pubname = 'supabase_realtime') THEN RETURN; END IF;
  FOREACH t IN ARRAY ARRAY['tresor_chat', 'tresor_board_items', 'tresor_board_threads'] LOOP
    IF NOT EXISTS (SELECT 1 FROM pg_publication_tables
                   WHERE pubname = 'supabase_realtime' AND schemaname = 'public' AND tablename = t) THEN
      EXECUTE format('ALTER PUBLICATION supabase_realtime ADD TABLE public.%I', t);
    END IF;
  END LOOP;
END $$;

-- ── 3. Functions ──────────────────────────────────────────────────────────
-- The author is always the person writing; the name is stored with it so a
-- live list needs no second query.
CREATE OR REPLACE FUNCTION public.tresor_set_author() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE v_me uuid := public.my_profile_id(); v_name text;
BEGIN
  SELECT COALESCE(NULLIF(btrim(p.display_name), ''), p.username, '') INTO v_name
    FROM public.profiles p WHERE p.id = v_me;
  IF TG_TABLE_NAME = 'tresor_chat' THEN
    NEW.author := v_me;
    NEW.author_name := COALESCE(v_name, '');
  ELSE
    IF TG_OP = 'INSERT' THEN NEW.owner := v_me; END IF;
    NEW.owner_name := COALESCE((SELECT COALESCE(NULLIF(btrim(p.display_name), ''), p.username, '')
                                FROM public.profiles p WHERE p.id = NEW.owner), '');
    NEW.updated_at := now();
  END IF;
  RETURN NEW;
END $$;
REVOKE ALL ON FUNCTION public.tresor_set_author() FROM PUBLIC, anon, authenticated;

DROP TRIGGER IF EXISTS tresor_chat_author ON public.tresor_chat;
CREATE TRIGGER tresor_chat_author BEFORE INSERT ON public.tresor_chat
  FOR EACH ROW EXECUTE FUNCTION public.tresor_set_author();
DROP TRIGGER IF EXISTS tresor_boards_owner ON public.tresor_boards;
CREATE TRIGGER tresor_boards_owner BEFORE INSERT OR UPDATE ON public.tresor_boards
  FOR EACH ROW EXECUTE FUNCTION public.tresor_set_author();

-- Full text search with excerpts; the hits are marked with « and ».
-- Runs with the rights of the person asking, so RLS decides what is found.
CREATE OR REPLACE FUNCTION public.tresor_find(p_query text)
RETURNS TABLE (id text, world text, section text, kind text, title text, snippet text, rank real)
LANGUAGE sql STABLE SET search_path = '' AS $$
  WITH q AS (SELECT websearch_to_tsquery('german', left(btrim(COALESCE(p_query, '')), 200)) AS q)
  SELECT e.id, e.world, e.section, e.kind, e.title,
         ts_headline('german',
           e.summary || ' ' || e.analysis || ' ' || e.counter || ' ' || e.full_text, q.q,
           'StartSel=«, StopSel=», MaxWords=30, MinWords=12, MaxFragments=2, FragmentDelimiter=" … "'),
         ts_rank(e.search, q.q)
  FROM public.tresor_entries e, q
  WHERE length(btrim(COALESCE(p_query, ''))) >= 2 AND e.search @@ q.q
  ORDER BY 7 DESC, e.sort
  LIMIT 40
$$;
REVOKE ALL ON FUNCTION public.tresor_find(text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.tresor_find(text) TO authenticated;

-- The status also names the profile asking, so the app knows its own
-- boards and messages.
CREATE OR REPLACE FUNCTION public.tresor_status() RETURNS jsonb
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT jsonb_build_object('allowed', public.tresor_allowed(), 'root', public.tresor_is_root(),
                            'me', CASE WHEN public.tresor_allowed() THEN public.my_profile_id() END)
$$;
REVOKE ALL ON FUNCTION public.tresor_status() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.tresor_status() TO authenticated;

-- A new entry tells everybody who follows its world, its section or the
-- whole Tresor, as long as they may still open it.
CREATE OR REPLACE FUNCTION public.tresor_notify_new() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE r record;
BEGIN
  FOR r IN
    SELECT DISTINCT f.user_id FROM public.tresor_follows f
    WHERE f.topic IN ('alles', 'welt:' || NEW.world, 'rubrik:' || NEW.section)
      AND (EXISTS (SELECT 1 FROM public.tresor_access a WHERE a.user_id = f.user_id)
        OR EXISTS (SELECT 1 FROM public.profiles p WHERE p.id = f.user_id AND p.role = 'root_admin'))
  LOOP
    BEGIN
      PERFORM public.fn_insert_notification_both(r.user_id, 'tresor', 'Neu im Tresor',
        NEW.title || ' (' || NEW.section || ')',
        jsonb_build_object('type', 'tresor', 'entry_id', NEW.id));
    EXCEPTION WHEN undefined_function THEN
      RETURN NEW;
    WHEN OTHERS THEN
      RAISE WARNING 'tresor notice not sent: %', SQLSTATE;
    END;
  END LOOP;
  RETURN NEW;
END $$;
REVOKE ALL ON FUNCTION public.tresor_notify_new() FROM PUBLIC, anon, authenticated;

DROP TRIGGER IF EXISTS tresor_entries_notify ON public.tresor_entries;
CREATE TRIGGER tresor_entries_notify AFTER INSERT ON public.tresor_entries
  FOR EACH ROW EXECUTE FUNCTION public.tresor_notify_new();

-- ── 4. Content ────────────────────────────────────────────────────────────
-- New entries. A recording whose transcript runs along with it.
INSERT INTO public.tresor_entries (id, world, section, kind, title, summary, analysis, counter,
  excerpt, lang, url, origin, date_from, date_text, place_name, place_lat, place_lng, evidence,
  sources, sort) VALUES
  ('kennedy-rede-1961', 'materie', 'Reden im Original', 'video',
   'Kennedy über Geheimhaltung: die Aufnahme',
   'Die Rede vor den Zeitungsverlegern vom 27. April 1961 als Aufnahme, mit dem englischen Text, der mitläuft.',
   'Zehn Tage nach der gescheiterten Landung in der Schweinebucht spricht Kennedy über Geheimhaltung und Pressefreiheit. Er sagt, eine freie Gesellschaft lehne geheime Gesellschaften, Eide und Verfahren ab, und bittet die Presse zugleich, sich bei Fragen der Sicherheit selbst zu beschränken.',
   'Die Rede wird oft als Warnung vor einer geheimen Weltregierung gedeutet. Mit der „Verschwörung“ meinte Kennedy aber den Kommunismus der Sowjetunion im Kalten Krieg. Die Aufnahme ist gekürzt: Es fehlt die Begrüßung am Anfang.',
   'The very word "secrecy" is repugnant in a free and open society.',
   'en', 'https://archive.org/details/youtube-D4IMewacE_A',
   'Aufnahme der Rede, gemeinfrei; Spiegel bei archive.org',
   '1961-04-27', '27. April 1961', 'Hotel Waldorf-Astoria, New York', 40.7564, -73.9738, 'belegt',
   '[{"titel": "Text der Rede bei der Kennedy-Bibliothek", "url": "https://www.jfklibrary.org/archives/other-resources/john-f-kennedy-speeches/american-newspaper-publishers-association-19610427"}]'::jsonb,
   3400)
ON CONFLICT (id) DO UPDATE SET world = EXCLUDED.world, section = EXCLUDED.section,
  kind = EXCLUDED.kind, title = EXCLUDED.title, summary = EXCLUDED.summary,
  analysis = EXCLUDED.analysis, counter = EXCLUDED.counter, excerpt = EXCLUDED.excerpt,
  lang = EXCLUDED.lang, url = EXCLUDED.url, origin = EXCLUDED.origin,
  date_from = EXCLUDED.date_from, date_text = EXCLUDED.date_text,
  place_name = EXCLUDED.place_name, place_lat = EXCLUDED.place_lat, place_lng = EXCLUDED.place_lng,
  evidence = EXCLUDED.evidence, sources = EXCLUDED.sources, sort = EXCLUDED.sort, updated_at = now();

-- Media and transcript: the times come from the subtitles of the recording.
UPDATE public.tresor_entries SET
  media_url = 'https://archive.org/download/youtube-D4IMewacE_A/D4IMewacE_A.mp4',
  transcript = $j$[{"t": 0.7, "text": "I want to talk about our common responsibilities in the face of a common danger."}, {"t": 6.6, "text": "The events of recent weeks may have helped to illuminate that challenge for some; but the dimensions of its threat have loomed large on the horizon for many years."}, {"t": 18.8, "text": "Whatever our hopes may be for the future for reducing this threat or living with it there is no escaping either the gravity or the totality of its challenge to our survival and to our"}, {"t": 33.1, "text": "security a challenge that confronts us in unaccustomed ways in every sphere of human activity."}, {"t": 42.1, "text": "This deadly challenge imposes upon our society two requirements of direct concern both to the press and to the President–two requirements that may seem almost contradictory in tone,"}, {"t": 56.4, "text": "but which must be reconciled and fulfilled if we are to meet this national peril."}, {"t": 62.8, "text": "I refer, first, to the need for a far greater public information; and, second, to the need for far greater official secrecy."}, {"t": 72.6, "text": "The very word \"secrecy\" is repugnant in a free and open society; and we are as a people inherently and historically opposed to secret societies, to secret oaths and to secret proceedings."}, {"t": 88.3, "text": "We decided long ago that the dangers of excessive and unwarranted concealment of pertinent facts far outweighed the dangers which are cited to justify it."}, {"t": 101.0, "text": "Even today, there is little value in opposing the threat of a closed society by imitating its arbitrary restrictions."}, {"t": 110.2, "text": "Even today, there is little value in insuring the survival of our nation if our traditions do not survive with it."}, {"t": 119.1, "text": "And there is very grave danger that an announced need for increased security will be seized upon by those anxious to expand its meaning to the very limits of official censorship"}, {"t": 132.1, "text": "and concealment."}, {"t": 134.1, "text": "That I do not intend to permit to the extent that it is in my control."}, {"t": 138.8, "text": "And no official of my Administration, whether his rank is high or low, civilian or military, should interpret my words here tonight as an excuse to censor the news, to stifle dissent,"}, {"t": 152.2, "text": "to cover up our mistakes or to withhold from the press and the public the facts they deserve to know."}, {"t": 160.1, "text": "But I do  ask every publisher, every editor, and every newsman in the nation to reexamine his own standards, and to recognize the nature of"}, {"t": 176.7, "text": "our country's peril."}, {"t": 178.7, "text": "In time of war, the government and the press have customarily joined in an effort based largely on self-discipline, to prevent unauthorized disclosures to the enemy."}, {"t": 192.4, "text": "In time of \"clear and present danger,\" the courts have held that even the privileged rights of the First Amendment must yield to the public's need for national security."}, {"t": 203.7, "text": "Today no war has been declared and however fierce the struggle may be, it may never be declared in the traditional fashion."}, {"t": 213.2, "text": "Our way of life is under attack."}, {"t": 216.9, "text": "Those who make themselves our enemy are advancing around the globe."}, {"t": 222.0, "text": "The survival of our friends is in danger."}, {"t": 225.3, "text": "And yet no war has been declared, no borders have been crossed by marching troops, no missiles have been fired."}, {"t": 234.3, "text": "If the press is awaiting a declaration of war before it imposes the self-discipline of combat conditions, then I can only say that no war ever posed a greater threat to"}, {"t": 245.8, "text": "our security."}, {"t": 247.8, "text": "If you are awaiting a finding of \"clear and present danger,\" then I can only say that the danger has never been more clear and its presence has never been more imminent."}, {"t": 258.7, "text": "It requires a change in outlook, a change in tactics, a change in missions by the government, by the people, by every businessman or labor leader, and by every newspaper."}, {"t": 272.0, "text": "For we are opposed around the world by a monolithic and ruthless conspiracy that relies primarily on covert means for expanding its sphere of influence on infiltration instead of invasion,"}, {"t": 287.6, "text": "on subversion instead of elections, on intimidation instead of free choice, on guerrillas by night instead of armies by day."}, {"t": 298.7, "text": "It is a system which has conscripted vast human and material resources into the building of a tightly knit, highly efficient machine that combines military, diplomatic, intelligence,"}, {"t": 313.2, "text": "economic, scientific and political operations."}, {"t": 317.7, "text": "Its preparations are concealed, not published."}, {"t": 321.1, "text": "Its mistakes are buried, not headlined."}, {"t": 324.4, "text": "Its dissenters are silenced, not praised."}, {"t": 327.8, "text": "No expenditure is questioned, no rumor is printed, no secret is revealed."}, {"t": 333.7, "text": "It conducts the Cold War, in short, with a war-time discipline no democracy would ever hope or wish to match."}, {"t": 342.4, "text": "Nevertheless, every democracy recognizes the necessary restraints of national security and the question remains whether those restraints need to be more strictly observed if we are"}, {"t": 356.5, "text": "to oppose this kind of attack as well as outright invasion."}, {"t": 361.9, "text": "For the facts of the matter are that this nation's foes have openly boasted of acquiring through our newspapers information they would otherwise hire agents to acquire through theft,"}, {"t": 374.9, "text": "bribery or espionage; that details of this nation's covert preparations to counter the enemy's covert operations have been available to every newspaper reader, friend and foe"}, {"t": 387.3, "text": "alike; that the size, the strength, the location and the nature of our forces and weapons, and our plans and strategy for their use, have all been pinpointed in the press and"}, {"t": 399.9, "text": "other news media to a degree sufficient to satisfy any foreign power; and that, in at least in one case, the publication of details concerning a secret mechanism whereby satellites"}, {"t": 414.0, "text": "were followed required its alteration at the expense of considerable time and money."}, {"t": 420.7, "text": "The newspapers which printed these stories were loyal, patriotic, responsible and well-meaning."}, {"t": 425.7, "text": "Had we been engaged in open warfare, they undoubtedly would not have published such items."}, {"t": 432.6, "text": "But in the absence of open warfare, they recognized only the tests of journalism and not the tests of national security."}, {"t": 441.5, "text": "And my question tonight is whether additional tests should not now be adopted."}, {"t": 446.8, "text": "The question is for you alone to answer."}, {"t": 450.2, "text": "No public official should answer it for you."}, {"t": 453.8, "text": "No governmental plan should impose its restraints against your will."}, {"t": 459.5, "text": "But I would be failing in my duty to the nation, in considering all of the responsibilities that we now bear and all of the means at hand to meet those responsibilities, if I did not"}, {"t": 471.0, "text": "commend this problem to your attention, and urge its thoughtful consideration."}, {"t": 476.5, "text": "On many earlier occasions, I have said--and your newspapers have constantly said that these are times that appeal to every citizen's sense of sacrifice and self-discipline."}, {"t": 490.1, "text": "They call out to every citizen to weigh his rights and comforts against his obligations to the common good."}, {"t": 498.2, "text": "I cannot now believe that those citizens who serve in the newspaper business consider themselves exempt from that appeal."}, {"t": 507.2, "text": "I have no intention of establishing a new Office of War Information to govern the flow of news."}, {"t": 513.3, "text": "I am not suggesting any new forms of censorship or any new types of security classifications."}, {"t": 519.8, "text": "I have no easy answer to the dilemma that I have posed, and would not seek to impose it if I had one."}, {"t": 527.5, "text": "But I am asking the members of the newspaper profession and the industry in this country to reexamine their own responsibilities, to consider the degree and the nature of the"}, {"t": 538.8, "text": "present danger, and to heed the duty of self-restraint which that danger imposes upon us all."}, {"t": 546.3, "text": "Every newspaper now asks itself, with respect to every story: \"Is it news?\" All I suggest is that you add the question: \"Is it in the interest of the national security?\""}, {"t": 557.5, "text": "And I hope that every group in America unions and businessmen and public officials at every level will ask the same question of their endeavors, and subject their actions to the"}, {"t": 568.5, "text": "same exacting tests."}, {"t": 571.4, "text": "And should the press of America consider and recommend the voluntary assumption of specific new steps or machinery, I can assure you that we will cooperate whole-heartedly with those"}, {"t": 583.3, "text": "recommendations."}, {"t": 584.7, "text": "Perhaps there will be no recommendations."}, {"t": 587.3, "text": "Perhaps there is no answer to the dilemma faced by a free and open society in a cold and secret war."}, {"t": 595.6, "text": "In times of peace, any discussion of this subject, and any action that results, are both painful and without precedent."}, {"t": 604.8, "text": "But this is a time of peace and peril which knows no precedent in history."}, {"t": 610.9, "text": "It is the unprecedented nature of this challenge that also gives rise to your second obligation--an obligation which I share."}, {"t": 620.3, "text": "And that is our obligation to inform and alert the American people to make certain that they possess all the facts that they need, and understand them as well the perils, the prospects,"}, {"t": 632.5, "text": "the purposes of our program and the choices that we face."}, {"t": 637.2, "text": "No President should fear public scrutiny of his program."}, {"t": 641.6, "text": "For from that scrutiny comes understanding; and from that understanding comes support or opposition."}, {"t": 648.1, "text": "And both are necessary."}, {"t": 650.0, "text": "I am not asking your newspapers to support the Administration, but I am asking your help in the tremendous task of informing and alerting the American people."}, {"t": 661.7, "text": "For I have complete confidence  in the response and dedication of our citizens whenever they are fully informed."}, {"t": 673.0, "text": "I not only could not stifle controversy among your readers I welcome it."}, {"t": 678.6, "text": "This Administration intends to be candid about its errors; for as a wise man once said: \"An error does not become a mistake until you refuse to correct it.\""}, {"t": 689.7, "text": "We intend to accept full responsibility for our errors; and we expect you to point them out when we miss them."}, {"t": 697.3, "text": "Without debate, without criticism, no Administration and no country can succeed and no republic can survive."}, {"t": 706.0, "text": "That is why the Athenian lawmaker Solon decreed it a crime for any citizen to shrink from controversy."}, {"t": 714.2, "text": "And that is why our press was protected by the First Amendment the only business in America specifically protected by the Constitution not primarily to amuse and entertain, not"}, {"t": 727.1, "text": "to emphasize the trivial and the sentimental, not to simply \"give the public what it wants\" but to inform, to arouse, to reflect, to state our dangers and our opportunities, to indicate"}, {"t": 741.1, "text": "our crises and our choices, to lead, mold, educate and sometimes even anger public opinion."}, {"t": 750.9, "text": "This means greater coverage and analysis of international news for it is no longer far away and foreign but close at hand and local."}, {"t": 761.4, "text": "It means greater attention to improved understanding of the news as well as improved transmission."}, {"t": 767.8, "text": "And it means, finally, that government at all levels, must meet its obligation to provide you with the fullest possible information outside the narrowest limits of national security"}, {"t": 781.1, "text": "and we intend to do it."}, {"t": 783.5, "text": "It was early in the Seventeenth Century that Francis Bacon remarked on three recent inventions already transforming the world: the compass, gunpowder and the printing press."}, {"t": 796.4, "text": "Now the links between the nations first forged by the compass have made us all citizens of the world, the hopes and threats of one becoming the hopes and threats of us all."}, {"t": 809.9, "text": "In that one world's efforts to live together, the evolution of gunpowder to its ultimate limit has warned mankind of the terrible consequences of failure."}, {"t": 822.5, "text": "And so it is to the printing press to the recorder of man's deeds, the keeper of his conscience, the courier of his news that we look for strength and assistance, confident"}, {"t": 835.8, "text": "that with your help man will be what he was born to be: free and independent."}]$j$::jsonb
WHERE id = 'kennedy-rede-1961';

-- One document in three releases: 2017 and 2022 with blackened parts, 2025 open.
UPDATE public.tresor_entries SET versions = $j$[
  {"titel": "CIA-Notiz über Oswald in Helsinki (1964)", "datum": "2017", "stand": "mit Schwärzungen",
   "url": "https://www.archives.gov/files/research/jfk/releases/104-10004-10143.pdf"},
  {"titel": "CIA-Notiz über Oswald in Helsinki (1964)", "datum": "2022", "stand": "mit Schwärzungen",
   "url": "https://www.archives.gov/files/research/jfk/releases/2022/104-10004-10143%5Bc06932208%5D.pdf"},
  {"titel": "CIA-Notiz über Oswald in Helsinki (1964)", "datum": "2025", "stand": "ohne Schwärzung",
   "url": "https://www.archives.gov/files/research/jfk/releases/2025/0318/104-10004-10143%20(C06932208).pdf"},
  {"titel": "CIA-Ausschnitt: Der Kennedy-Mord und die Geheimdienste (1964)", "datum": "2017", "stand": "mit Schwärzungen",
   "url": "https://www.archives.gov/files/research/jfk/releases/104-10003-10041.pdf"},
  {"titel": "CIA-Ausschnitt: Der Kennedy-Mord und die Geheimdienste (1964)", "datum": "2022", "stand": "mit Schwärzungen",
   "url": "https://www.archives.gov/files/research/jfk/releases/2022/104-10003-10041.pdf"},
  {"titel": "CIA-Ausschnitt: Der Kennedy-Mord und die Geheimdienste (1964)", "datum": "2025", "stand": "ohne Schwärzung",
   "url": "https://www.archives.gov/files/research/jfk/releases/2025/0318/104-10003-10041.pdf"}
]$j$::jsonb
WHERE id = 'jfk-2025';

-- Places for entries that had none.
UPDATE public.tresor_entries t SET place_name = v.n, place_lat = v.la, place_lng = v.lo
FROM (VALUES
  ('wikileaks-depeschen', 'US-Außenministerium, Washington', 38.8946, -77.0484),
  ('frus', 'US-Außenministerium, Washington', 38.8946, -77.0484),
  ('uber-files', 'San Francisco', 37.7749, -122.4194),
  ('protokolle-original', 'Sankt Petersburg', 59.9343, 30.3351),
  ('candide', 'Genf', 46.2044, 6.1432),
  ('paine-vernunft', 'Paris', 48.8566, 2.3522),
  ('majestic-12', 'Burbank, Kalifornien', 34.1808, -118.3090)
) AS v(id, n, la, lo)
WHERE t.id = v.id;

-- Full texts in German for the search: own summaries of public documents.
UPDATE public.tresor_entries t SET full_text = v.txt
FROM (VALUES
  ('northwoods-original', $t$Die Vorlage vom 13. März 1962 trägt den Titel „Justification for US Military Intervention in Cuba“. Die Stabschefs schlagen Vorwände für einen Krieg gegen Kuba vor: einen Angriff auf den Stützpunkt Guantanamo vortäuschen, ein amerikanisches Schiff in der Bucht von Guantanamo sprengen und Kuba die Schuld geben, Anschläge in Miami und Washington inszenieren und ein Flugzeug abschießen lassen, das in Wahrheit eine leere, ferngesteuerte Maschine ist. Verteidigungsminister McNamara und Präsident Kennedy lehnten ab. Freigegeben wurde das Papier 1997 durch die Prüfstelle für die JFK-Akten.$t$),
  ('cointelpro-church', $t$Band III des Church-Ausschusses von 1976 beschreibt das Programm COINTELPRO des FBI von 1956 bis 1971. Ziel waren die Kommunistische Partei, die Sozialistische Arbeiterpartei, rassistische Gruppen, schwarze Bürgerrechtsgruppen und die Neue Linke. Das FBI verschickte anonyme Briefe, streute Gerüchte bei Arbeitgebern und Familien und versuchte, Gruppen gegeneinander aufzubringen. Martin Luther King erhielt 1964 einen anonymen Brief, den der Ausschuss als Aufforderung zum Selbstmord las. Der Ausschuss nannte das Programm eine verdeckte Unterdrückung von Meinungen.$t$),
  ('folter-bericht', $t$Die Zusammenfassung des Senatsberichts von 2014 nennt 20 Ergebnisse. Die CIA hielt mindestens 119 Menschen fest, mindestens 26 davon zu Unrecht. Khalid Scheich Mohammed wurde 183 Mal dem Waterboarding unterzogen, Abu Subaida 83 Mal. Die CIA gab dem Weißen Haus, dem Kongress und der Öffentlichkeit falsche Angaben über Wirkung und Härte der Verhöre. Der vollständige Bericht mit rund 6.700 Seiten bleibt unter Verschluss.$t$),
  ('family-jewels', $t$Die Sammlung umfasst fast 700 Seiten aus dem Jahr 1973. Sie nennt Pläne, Fidel Castro mit Hilfe der Mafia zu töten, die Überwachung der Antikriegsbewegung in der Operation CHAOS, das Abhören von Journalisten 1963, das Öffnen von Briefen zwischen den USA und der Sowjetunion und die jahrelange Haft des sowjetischen Überläufers Nossenko. Die CIA gab die Sammlung 2007 mit Schwärzungen frei.$t$),
  ('mkultra-rockefeller', $t$Die Rockefeller-Kommission berichtete 1975 über Drogenversuche der CIA. Sie schildert den Tod des Biochemikers Frank Olson, der 1953 ohne sein Wissen LSD bekam und Tage später aus einem Hotelfenster in New York stürzte. Die Kommission stellte fest, dass die CIA Versuche an Menschen ohne deren Zustimmung durchführte und die meisten Unterlagen 1973 vernichtet wurden.$t$),
  ('iran-contra-walsh', $t$Sonderermittler Lawrence Walsh legte 1993 seinen Abschlussbericht vor. Die Regierung Reagan verkaufte 1985 und 1986 heimlich Raketen an den Iran, um Geiseln im Libanon frei zu bekommen. Ein Teil der Erlöse ging an die Contras in Nicaragua, obwohl der Boland-Zusatz des Kongresses das verbot. Walsh klagte 14 Personen an, elf wurden verurteilt. Die Urteile gegen North und Poindexter wurden aufgehoben, Präsident Bush begnadigte 1992 sechs Beteiligte.$t$),
  ('tuskegee-nara', $t$In der Studie des öffentlichen Gesundheitsdienstes der USA wurden ab 1932 rund 600 schwarze Männer in Alabama beobachtet, etwa 400 davon mit Syphilis. Man sagte ihnen nicht, woran sie litten, und gab ihnen auch dann kein Penicillin, als es ab Ende der 1940er Jahre die übliche Behandlung war. Ein Bericht der Nachrichtenagentur AP machte die Studie 1972 öffentlich, danach wurde sie beendet. Präsident Clinton entschuldigte sich 1997.$t$),
  ('blue-book', $t$Die US-Luftwaffe sammelte von 1947 bis 1969 in den Projekten Sign, Grudge und Blue Book 12.618 Meldungen über unbekannte Flugobjekte. 701 davon blieben ungeklärt. Nach dem Condon-Bericht der Universität Colorado stellte die Luftwaffe das Projekt 1969 ein, weil sie keine Gefahr für die Sicherheit und keinen Beleg für außerirdische Fahrzeuge sah.$t$),
  ('jfk-2025', $t$Am 18. März 2025 stellte das Nationalarchiv nach einer Anordnung des Präsidenten vom 23. Januar rund 2.200 Dateien mit etwa 63.000 Seiten ohne die bisherigen Schwärzungen online. Darunter sind Unterlagen der CIA über Lee Harvey Oswald, über Operationen gegen Kuba und über Mitarbeiter im Ausland. Der Vergleich mit den Freigaben von 2017 und 2022 zeigt, was bisher geschwärzt war: oft Namen von Mitarbeitern, Orte von Dienststellen und Quellen.$t$),
  ('majestic-12', $t$Die Papiere über einen geheimen Ausschuss namens Majestic 12 tauchten 1984 auf einem Film auf, der anonym an einen Fernsehproduzenten geschickt wurde. Sie sollen beweisen, dass Präsident Truman 1947 einen Ausschuss zur Untersuchung abgestürzter Raumschiffe einsetzte. Das FBI bezeichnet das Dokument als völlig gefälscht. Die Unterschrift Trumans gleicht genau einer Unterschrift aus einem Brief vom 1. Oktober 1947, sie wurde also kopiert.$t$),
  ('epstein-abkommen', $t$Im September 2007 unterschrieben die Bundesstaatsanwaltschaft in Südflorida und Epsteins Anwälte ein Nichtverfolgungsabkommen. Epstein bekannte sich vor einem Gericht des Bundesstaats schuldig, bekam 18 Monate Haft, saß rund 13 davon ab und durfte tagsüber zur Arbeit. Die Betroffenen wurden nicht informiert; ein Bundesrichter stellte 2019 fest, dass damit ihr Recht auf Beteiligung verletzt wurde. Der Prüfbericht der Berufsaufsicht von 2020 nennt Acostas Entscheidung ein schlechtes Urteilsvermögen, sieht aber kein berufliches Fehlverhalten.$t$),
  ('epstein-tod-bericht', $t$Der Generalinspekteur des Justizministeriums fand 2023 schwere Versäumnisse der Gefängnisbehörde: Epstein hatte keinen Zellengenossen, Wachen machten die vorgeschriebenen Runden nicht und trugen sie trotzdem in Listen ein, Kameras zeichneten nur teilweise auf. Einen Hinweis, der dem Befund der Gerichtsmedizin widerspricht, fand der Bericht nicht: Epstein tötete sich danach selbst.$t$),
  ('edgewood', $t$Im Arsenal von Edgewood in Maryland testete die US-Armee von 1955 bis 1975 chemische Stoffe an rund 6.700 Soldaten, darunter Nervengifte, LSD und das Mittel BZ. Viele wussten nicht genau, was sie bekamen. Das Ministerium für Veteranen bietet ihnen heute Untersuchungen und Hilfe an.$t$),
  ('protokolle-original', $t$Die Protokolle sind eine Fälschung. Sie erschienen zuerst 1903 in der Zeitung „Znamja“ in Sankt Petersburg. 1921 wies die Londoner Zeitung The Times nach, dass große Teile aus Maurice Jolys Streitschrift gegen Napoleon III. von 1864 abgeschrieben sind. Ein Gericht in Bern nannte sie 1935 Plagiat und Schundliteratur; das Urteil wurde 1937 nur aus formalen Gründen aufgehoben. Die Nationalsozialisten benutzten sie zur Hetze gegen Juden.$t$),
  ('kennedy-rede-1961', $t$Kennedy sprach am 27. April 1961 im Hotel Waldorf-Astoria vor der Vereinigung der Zeitungsverleger. Er nennt Geheimhaltung in einer freien Gesellschaft verwerflich und spricht von geheimen Gesellschaften, Eiden und Verfahren, die das amerikanische Volk ablehne. Zugleich warnt er vor einer weltweiten, rücksichtslosen Verschwörung, die mit verdeckten Mitteln arbeite, und bittet die Presse, bei jeder Meldung zu fragen, ob sie der Sicherheit des Landes schadet. Gemeint ist der Kommunismus der Sowjetunion.$t$)
) AS v(id, txt)
WHERE t.id = v.id;

-- People and links, each link with its proof.
INSERT INTO public.tresor_people (id, name, kind, role, summary) VALUES
  ('kennedy', 'John F. Kennedy', 'person', 'Präsident der USA 1961 bis 1963', 'Lehnte die Vorlage Northwoods ab, 1963 in Dallas ermordet.'),
  ('mcnamara', 'Robert McNamara', 'person', 'US-Verteidigungsminister 1961 bis 1968', 'Empfänger der Vorlage Northwoods.'),
  ('king', 'Martin Luther King', 'person', 'Bürgerrechtler', 'Wurde vom FBI überwacht und unter Druck gesetzt.'),
  ('bourla', 'Albert Bourla', 'person', 'Vorstandschef von Pfizer', 'Tauschte 2021 SMS mit der EU-Kommissionspräsidentin.'),
  ('nsa', 'National Security Agency', 'organisation', 'Abhördienst der USA', 'Ihre Unterlagen gab Snowden 2013 an Journalisten.')
ON CONFLICT (id) DO UPDATE SET name = EXCLUDED.name, kind = EXCLUDED.kind,
  role = EXCLUDED.role, summary = EXCLUDED.summary;

INSERT INTO public.tresor_entry_people (entry_id, person_id, role) VALUES
  ('northwoods-original', 'mcnamara', 'Empfänger'),
  ('northwoods-original', 'lemnitzer', 'Unterzeichner'),
  ('cointelpro-church', 'king', 'Überwacht'),
  ('vdl-sms', 'bourla', 'Gesprächspartner'),
  ('snowden-dokumente', 'nsa', 'Behörde'),
  ('snowden-dokumente', 'snowden', 'Quelle'),
  ('kennedy-rede-1961', 'kennedy', 'Redner'),
  ('jfk-2025', 'kennedy', 'Opfer des Attentats')
ON CONFLICT (entry_id, person_id) DO UPDATE SET role = EXCLUDED.role;

INSERT INTO public.tresor_links (from_id, to_id, kind, evidence, evidence_url) VALUES
  ('lemnitzer', 'mcnamara', 'Vorlage Northwoods an den Minister', 'Vorlage der Stabschefs vom 13. März 1962', 'https://nsarchive2.gwu.edu/news/20010430/northwoods.pdf'),
  ('hoover', 'king', 'Überwachung durch das FBI', 'Bericht des Church-Ausschusses, Band III, 1976', 'https://www.intelligence.senate.gov/sites/default/files/94755_III.pdf'),
  ('vdleyen', 'bourla', 'SMS zum Impfstoffvertrag 2021', 'Urteil des EU-Gerichts T-36/23 vom 14. Mai 2025', 'https://curia.europa.eu/juris/documents.jsf?num=T-36/23'),
  ('snowden', 'nsa', 'Unterlagen weitergegeben', 'Veröffentlichte NSA-Dokumente, gesammelt von der EFF', 'https://www.eff.org/nsa-spying/nsadocs'),
  ('kennedy', 'mcnamara', 'Präsident und Verteidigungsminister', 'Vorlage Northwoods, an den Minister gerichtet', 'https://nsarchive2.gwu.edu/news/20010430/northwoods.pdf')
ON CONFLICT (from_id, to_id, kind) DO UPDATE SET evidence = EXCLUDED.evidence,
  evidence_url = EXCLUDED.evidence_url;

-- Cases to solve, each with a proven solution in a Tresor entry.
INSERT INTO public.tresor_cases (id, world, title, intro, steps, solution, proof, points, sort) VALUES
  ('fall-epstein-abkommen', 'materie', 'Wie kam Epstein 2008 so mild davon?',
   'Polizei und FBI ermittelten 2006 in Palm Beach gegen Jeffrey Epstein. Finde heraus, wie das Verfahren endete und warum es 2019 neu begann.',
   $j$[
    {"frage": "Wer handelte 2007 für den Bund das Nichtverfolgungsabkommen aus?", "antworten": ["Alexander Acosta, US-Staatsanwalt in Südflorida", "Ghislaine Maxwell", "Jes Staley von JPMorgan"], "richtig": 0, "erklaerung": "Acosta leitete damals die Bundesstaatsanwaltschaft in Südflorida. Später wurde er Arbeitsminister.", "akte": "epstein-abkommen"},
    {"frage": "Welche Strafe bekam Epstein 2008?", "antworten": ["Lebenslange Haft", "18 Monate Haft, von denen er rund 13 absaß, mit Freigang zur Arbeit", "Nur eine Geldstrafe"], "richtig": 1, "erklaerung": "Er bekannte sich vor einem Gericht des Bundesstaats Florida schuldig und durfte tagsüber das Gefängnis verlassen.", "akte": "epstein-abkommen"},
    {"frage": "Wer klagte ihn 2019 neu an?", "antworten": ["Ein Gericht in Palm Beach", "Der US-Kongress", "Die Bundesstaatsanwaltschaft in New York"], "richtig": 2, "erklaerung": "Die Staatsanwaltschaft im Southern District of New York sah sich nicht an das Abkommen aus Florida gebunden.", "akte": "epstein-anklage-2019"}
   ]$j$::jsonb,
   'Das Abkommen von 2007 schützte Epstein in Florida vor einer Bundesanklage. New York klagte ihn im Juli 2019 wegen Menschenhandels an. Er starb im August 2019 in Haft, bevor es zum Prozess kam. Der Prüfbericht von 2020 nennt Acostas Entscheidung ein schlechtes Urteilsvermögen.',
   'epstein-abkommen', 60, 1),
  ('fall-northwoods', 'materie', 'Der Plan Northwoods',
   '1962 legten die Stabschefs der USA dem Verteidigungsminister ein Papier vor. Was stand darin, und was wurde daraus?',
   $j$[
    {"frage": "Wer unterschrieb die Vorlage?", "antworten": ["J. Edgar Hoover", "Lyman Lemnitzer, Vorsitzender der Stabschefs", "Richard Helms"], "richtig": 1, "erklaerung": "Lemnitzer unterschrieb für die Vereinigten Stabschefs.", "akte": "northwoods-original"},
    {"frage": "Was schlug das Papier vor?", "antworten": ["Vorgetäuschte Anschläge, die man Kuba anlasten wollte", "Ein Friedensabkommen mit Kuba", "Den Abzug der Truppen aus Europa"], "richtig": 0, "erklaerung": "Genannt werden unter anderem ein gesprengtes Schiff in Guantanamo und inszenierte Anschläge in Miami.", "akte": "northwoods-original"},
    {"frage": "Was wurde daraus?", "antworten": ["Der Plan wurde 1963 ausgeführt", "Die Regierung Kennedy lehnte ab, nichts davon geschah", "Er wurde nie jemandem vorgelegt"], "richtig": 1, "erklaerung": "Kennedy und McNamara lehnten ab. Lemnitzer verlor noch 1962 den Vorsitz und ging zur NATO.", "akte": "northwoods-original"}
   ]$j$::jsonb,
   'Northwoods zeigt, dass die Militärführung 1962 Täuschungen der eigenen Bevölkerung plante. Bekannt wurde das Papier erst 1997, als die Prüfstelle für die JFK-Akten es freigab. Ausgeführt wurde es nie.',
   'northwoods-original', 50, 2),
  ('fall-iran-contra', 'materie', 'Waffen für Geiseln, Geld für Rebellen',
   'Mitte der 1980er Jahre lief im Weißen Haus ein geheimes Geschäft. Folge dem Geld.',
   $j$[
    {"frage": "Was verkaufte die Regierung Reagan heimlich?", "antworten": ["Öl an die Sowjetunion", "Raketen an den Iran", "Gold an die Schweiz"], "richtig": 1, "erklaerung": "Die Waffen sollten helfen, Geiseln im Libanon frei zu bekommen.", "akte": "iran-contra-walsh"},
    {"frage": "Wohin floss ein Teil des Geldes?", "antworten": ["An die Contras in Nicaragua, obwohl der Kongress das verboten hatte", "In den Bau von Schulen", "An die Vereinten Nationen"], "richtig": 0, "erklaerung": "Das Verbot hieß Boland-Zusatz.", "akte": "iran-contra-walsh"},
    {"frage": "Wie endeten mehrere Verfahren?", "antworten": ["Alle Angeklagten bekamen lebenslang", "Es gab nie eine Anklage", "Präsident Bush begnadigte 1992 sechs Beteiligte"], "richtig": 2, "erklaerung": "Unter den Begnadigten war der frühere Verteidigungsminister Weinberger.", "akte": "iran-contra-walsh"}
   ]$j$::jsonb,
   'Sonderermittler Walsh klagte 14 Personen an, elf wurden verurteilt. Die Urteile gegen North und Poindexter wurden aufgehoben, weil ihre Aussagen vor dem Kongress geschützt waren. Sechs weitere Beteiligte begnadigte Präsident Bush 1992.',
   'iran-contra-walsh', 50, 3),
  ('fall-protokolle', 'materie', 'Woher kommen die „Protokolle“?',
   'Ein angeblicher Geheimplan zur Weltherrschaft wurde millionenfach gedruckt. Prüfe, was wirklich dahintersteckt.',
   $j$[
    {"frage": "Wo erschienen die Protokolle zuerst?", "antworten": ["1903 in einer Zeitung in Sankt Petersburg", "1776 in Paris", "1950 in Berlin"], "richtig": 0, "erklaerung": "Die Zeitung hieß Znamja und gehörte einem bekannten Judenhasser.", "akte": "protokolle-original"},
    {"frage": "Wovon wurden große Teile abgeschrieben?", "antworten": ["Von der Bibel", "Von einer Streitschrift gegen Napoleon III. von 1864", "Von einem Gesetzbuch"], "richtig": 1, "erklaerung": "Maurice Joly schrieb sie, sie hatte mit Juden nichts zu tun.", "akte": "protokolle-original"},
    {"frage": "Wer wies das 1921 nach?", "antworten": ["Der Vatikan", "Niemand", "Die Londoner Zeitung The Times"], "richtig": 2, "erklaerung": "Der Korrespondent Philip Graves legte die Texte nebeneinander.", "akte": "protokolle-original"}
   ]$j$::jsonb,
   'Die Protokolle sind eine nachgewiesene Fälschung. Ein Gericht in Bern nannte sie 1935 Plagiat und Schundliteratur. Trotzdem wurden sie zur Hetze gegen Juden benutzt, besonders von den Nationalsozialisten.',
   'protokolle-original', 50, 4),
  ('fall-mkultra', 'energie', 'Die Spur von MKUltra',
   'Die CIA testete über Jahre Drogen an Menschen. Fast alle Akten sollten verschwinden. Finde heraus, wie es trotzdem herauskam.',
   $j$[
    {"frage": "Wer leitete die Versuche?", "antworten": ["Oliver North", "Edward Snowden", "Sidney Gottlieb"], "richtig": 2, "erklaerung": "Gottlieb war Chemiker der CIA.", "akte": "mkultra-rockefeller"},
    {"frage": "Was ließ CIA-Direktor Helms 1973 tun?", "antworten": ["Die meisten MKUltra-Akten vernichten", "Alle Akten veröffentlichen", "Das Programm verdoppeln"], "richtig": 0, "erklaerung": "Kurz vor seinem Abschied ordnete er die Vernichtung an.", "akte": "mkultra-rockefeller"},
    {"frage": "Wie kam 1977 doch vieles ans Licht?", "antworten": ["Ein Spion brachte sie aus Moskau", "Rund 20.000 Seiten Abrechnungen waren falsch abgelegt und überstanden die Vernichtung", "Gottlieb schrieb ein Buch"], "richtig": 1, "erklaerung": "Eine Anfrage nach dem Informationsfreiheitsgesetz brachte sie zutage, danach folgte eine Anhörung im Senat.", "akte": "mkultra-rockefeller"}
   ]$j$::jsonb,
   'MKUltra lief von 1953 bis 1973. Die CIA gab Menschen ohne ihr Wissen Drogen wie LSD. Der Biochemiker Frank Olson starb 1953 nach einem solchen Versuch. Die Rockefeller-Kommission 1975 und der Senat 1977 machten das öffentlich.',
   'mkultra-rockefeller', 60, 5),
  ('fall-tuskegee', 'energie', 'Vierzig Jahre ohne Behandlung',
   'In Alabama beobachteten Ärzte des Staates kranke Männer, statt sie zu heilen. Finde heraus, wie lange und warum es endete.',
   $j$[
    {"frage": "Wie lange lief die Studie?", "antworten": ["Ein Jahr", "Zehn Jahre", "Von 1932 bis 1972, vierzig Jahre"], "richtig": 2, "erklaerung": "Sie lief über vier Jahrzehnte.", "akte": "tuskegee-nara"},
    {"frage": "Was wurde den kranken Männern vorenthalten?", "antworten": ["Penicillin, die übliche Behandlung ab Ende der 1940er Jahre", "Brillen", "Nichts"], "richtig": 0, "erklaerung": "Man sagte ihnen nicht einmal, dass sie Syphilis hatten.", "akte": "tuskegee-nara"},
    {"frage": "Wodurch endete die Studie?", "antworten": ["Durch ein Gesetz von 1932", "Ein Bericht der Nachrichtenagentur AP machte sie 1972 öffentlich", "Die Männer zogen weg"], "richtig": 1, "erklaerung": "Nach dem Bericht wurde die Studie noch im selben Jahr beendet.", "akte": "tuskegee-nara"}
   ]$j$::jsonb,
   'Rund 600 Männer nahmen teil, etwa 400 davon hatten Syphilis. Präsident Clinton entschuldigte sich 1997 im Namen der Regierung. Die Studie führte zu strengen Regeln für Versuche an Menschen.',
   'tuskegee-nara', 50, 6),
  ('fall-sms', 'vorhang', 'Die verschwundenen SMS',
   'Beim größten Impfstoffvertrag der EU schrieben sich zwei Chefs Kurznachrichten. Was wurde daraus?',
   $j$[
    {"frage": "Wer klagte auf Herausgabe der SMS?", "antworten": ["Pfizer selbst", "Die Zeitung New York Times und eine Journalistin", "Niemand"], "richtig": 1, "erklaerung": "Die Klage lief am Gericht der EU unter dem Zeichen T-36/23.", "akte": "vdl-sms"},
    {"frage": "Was entschied das Gericht im Mai 2025?", "antworten": ["Die Kommission hatte nicht schlüssig erklärt, warum sie die SMS nicht herausgab", "Die SMS müssen sofort ins Netz", "Die Klage war unzulässig"], "richtig": 0, "erklaerung": "Das Gericht hob die Ablehnung der Kommission auf.", "akte": "vdl-sms"},
    {"frage": "Um welchen Vertrag ging es?", "antworten": ["Um Agrarhilfen", "Um eine Wahl", "Um bis zu 1,8 Milliarden Impfdosen von 2021"], "richtig": 2, "erklaerung": "Es war der größte Impfstoffvertrag der EU.", "akte": "vdl-sms"}
   ]$j$::jsonb,
   'Die Kommission musste neu entscheiden. Ob die SMS noch existieren, ist offen: Die Kommission sagt, sie habe sie nicht gefunden.',
   'vdl-sms', 40, 7),
  ('fall-majestic', 'ursprung', 'Majestic 12: echt oder falsch?',
   'Ein Papier soll beweisen, dass die USA 1947 abgestürzte Raumschiffe untersuchten. Prüfe die Spur.',
   $j$[
    {"frage": "Wann tauchten die Papiere auf?", "antworten": ["1947 in einer Zeitung", "1984 auf einem Film, der anonym verschickt wurde", "2020 im Internet"], "richtig": 1, "erklaerung": "Ein Fernsehproduzent bekam den Film ohne Absender.", "akte": "majestic-12"},
    {"frage": "Was sagt das FBI dazu?", "antworten": ["Das Papier sei völlig gefälscht", "Es sei echt", "Es kenne das Papier nicht"], "richtig": 0, "erklaerung": "So steht es in den Unterlagen des FBI zu Majestic 12.", "akte": "majestic-12"},
    {"frage": "Welcher Fehler verrät die Fälschung?", "antworten": ["Es ist auf Deutsch geschrieben", "Das Papier ist neu gedruckt", "Trumans Unterschrift gleicht genau der aus einem anderen Brief"], "richtig": 2, "erklaerung": "Echte Unterschriften sind nie völlig gleich; diese wurde kopiert.", "akte": "majestic-12"}
   ]$j$::jsonb,
   'Majestic 12 gilt als Fälschung. Weder Luftwaffe noch FBI fanden Belege, dass es den Ausschuss gab.',
   'majestic-12', 40, 8)
ON CONFLICT (id) DO UPDATE SET world = EXCLUDED.world, title = EXCLUDED.title,
  intro = EXCLUDED.intro, steps = EXCLUDED.steps, solution = EXCLUDED.solution,
  proof = EXCLUDED.proof, points = EXCLUDED.points, sort = EXCLUDED.sort;
