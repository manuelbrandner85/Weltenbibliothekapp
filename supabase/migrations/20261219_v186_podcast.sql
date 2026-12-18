-- Weltenbibliothek 7.0: Podcast je Welt.
-- Der Admin legt eine Folge an (Welt, Thema, Quellen, Format, Laenge,
-- Sprecher). Der Worker schreibt mit einer kostenlosen KI das Skript, der
-- Admin liest und aendert es. GitHub Actions vertont es (Qwen3-TTS, 0 Euro)
-- und legt die Audiodatei als Release-Datei im oeffentlichen Repo ab.
-- Nutzer sehen nur freigegebene Folgen. Schreiben nur ueber den Worker
-- (service_role), daher gibt es fuer Nutzer keine Schreib-Policy.
-- Wiederholbar (IF NOT EXISTS / DROP POLICY IF EXISTS).

CREATE TABLE IF NOT EXISTS public.podcast_episodes (
  id            uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  world         text NOT NULL CHECK (world IN ('materie','energie','vorhang','ursprung')),
  topic         text NOT NULL CHECK (char_length(topic) BETWEEN 2 AND 80),
  episode_no    int  NOT NULL DEFAULT 1 CHECK (episode_no >= 1),
  title         text NOT NULL DEFAULT '' CHECK (char_length(title) <= 160),
  summary       text NOT NULL DEFAULT '' CHECK (char_length(summary) <= 2000),
  format        text NOT NULL DEFAULT 'gespraech'
                CHECK (format IN ('gespraech','interview','pro_contra','nachrichten')),
  minutes       int  NOT NULL DEFAULT 10 CHECK (minutes BETWEEN 3 AND 30),
  tone          text NOT NULL DEFAULT 'ruhig' CHECK (char_length(tone) <= 40),
  speakers      jsonb NOT NULL DEFAULT '[]'::jsonb,
  sources       jsonb NOT NULL DEFAULT '[]'::jsonb,
  script        jsonb NOT NULL DEFAULT '[]'::jsonb,
  status        text NOT NULL DEFAULT 'entwurf'
                CHECK (status IN ('entwurf','skript','vertonung','fertig','freigegeben','zurueckgezogen','fehler')),
  probe_url     text,
  audio_url     text,
  audio_asset_id bigint,
  probe_asset_id bigint,
  duration_sec  int,
  size_bytes    bigint,
  error         text,
  created_by    text,
  created_at    timestamptz NOT NULL DEFAULT now(),
  updated_at    timestamptz NOT NULL DEFAULT now(),
  released_at   timestamptz
);

CREATE INDEX IF NOT EXISTS podcast_episodes_world_idx
  ON public.podcast_episodes (world, topic, episode_no);
CREATE INDEX IF NOT EXISTS podcast_episodes_status_idx
  ON public.podcast_episodes (status);

ALTER TABLE public.podcast_episodes ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS podcast_episodes_read_released ON public.podcast_episodes;
CREATE POLICY podcast_episodes_read_released ON public.podcast_episodes
  FOR SELECT TO anon, authenticated
  USING (status = 'freigegeben');

-- Nutzer duerfen nur lesen; die Spalten mit Arbeitsstand sieht die App nicht.
REVOKE ALL ON public.podcast_episodes FROM anon, authenticated;
GRANT SELECT (id, world, topic, episode_no, title, summary, format, minutes,
              speakers, sources, script, audio_url, duration_sec, size_bytes,
              released_at, created_at)
  ON public.podcast_episodes TO anon, authenticated;
