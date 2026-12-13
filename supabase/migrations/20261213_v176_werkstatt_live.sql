-- v176: Werkstatt berichtet live. Tagebuch je Auftrag, Schritte zum Abhaken,
-- Aenderungen und Wuensche in Alltagssprache, Pause beim Abo-Limit, Teile,
-- Kontrolle nach dem Livegang. Mehrfach ausfuehrbar.
-- Alles bleibt nur fuer den Worker und den Bau-Ablauf (service_role) lesbar.

ALTER TABLE godmode_requests ADD COLUMN IF NOT EXISTS steps           jsonb NOT NULL DEFAULT '[]'::jsonb;
ALTER TABLE godmode_requests ADD COLUMN IF NOT EXISTS wishes          jsonb NOT NULL DEFAULT '[]'::jsonb;
ALTER TABLE godmode_requests ADD COLUMN IF NOT EXISTS changes         jsonb NOT NULL DEFAULT '[]'::jsonb;
ALTER TABLE godmode_requests ADD COLUMN IF NOT EXISTS parts           jsonb NOT NULL DEFAULT '[]'::jsonb;
ALTER TABLE godmode_requests ADD COLUMN IF NOT EXISTS rule_suggestion text;
ALTER TABLE godmode_requests ADD COLUMN IF NOT EXISTS handover        text;
ALTER TABLE godmode_requests ADD COLUMN IF NOT EXISTS attempts        integer NOT NULL DEFAULT 0;
ALTER TABLE godmode_requests ADD COLUMN IF NOT EXISTS heartbeat_at    timestamptz;
ALTER TABLE godmode_requests ADD COLUMN IF NOT EXISTS resume_at       timestamptz;
ALTER TABLE godmode_requests ADD COLUMN IF NOT EXISTS warte_bis       timestamptz;
ALTER TABLE godmode_requests ADD COLUMN IF NOT EXISTS merged_at       timestamptz;
ALTER TABLE godmode_requests ADD COLUMN IF NOT EXISTS merge_sha       text;
ALTER TABLE godmode_requests ADD COLUMN IF NOT EXISTS live_check      text;
ALTER TABLE godmode_requests ADD COLUMN IF NOT EXISTS after_id        uuid;
ALTER TABLE godmode_requests ADD COLUMN IF NOT EXISTS part_no         integer;

-- paused: Abo-Limit, grosser Auftrag oder wartet auf den vorigen Teil
ALTER TABLE godmode_requests DROP CONSTRAINT IF EXISTS godmode_requests_status_check;
ALTER TABLE godmode_requests ADD CONSTRAINT godmode_requests_status_check
  CHECK (status IN (
    'queued','planning','awaiting_answers','issue_created','building','checking','paused',
    'ready','pr_open','merged','failed','rejected','cancelled','reverted'
  ));

CREATE TABLE IF NOT EXISTS werkstatt_events (
  id         bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  request_id uuid NOT NULL REFERENCES godmode_requests(id) ON DELETE CASCADE,
  created_at timestamptz NOT NULL DEFAULT now(),
  kind       text NOT NULL CHECK (kind IN
    ('claude','aktiv','phase','bild','fehler','nachricht','frage','antwort')),
  text       text NOT NULL CHECK (char_length(text) BETWEEN 1 AND 2400),
  detail     text,
  gelesen_at timestamptz
);
CREATE INDEX IF NOT EXISTS werkstatt_events_request_idx ON werkstatt_events (request_id, id);
ALTER TABLE werkstatt_events ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON werkstatt_events FROM anon, authenticated;
