-- v177: Vorrat an Vorschlaegen fuer die Werkstatt, geschrieben von Claude.
-- Nur der Worker und der Bau-Ablauf (service_role) lesen und schreiben.
-- Mehrfach ausfuehrbar.
CREATE TABLE IF NOT EXISTS werkstatt_ideen (
  id          bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  created_at  timestamptz NOT NULL DEFAULT now(),
  world       text NOT NULL DEFAULT '' CHECK (world IN ('','materie','energie','vorhang','ursprung')),
  type        text NOT NULL,
  category    text NOT NULL,
  title       text NOT NULL CHECK (char_length(title) BETWEEN 1 AND 120),
  description text NOT NULL CHECK (char_length(description) <= 600),
  reason      text NOT NULL DEFAULT '',
  impact      smallint NOT NULL DEFAULT 3,
  effort      smallint NOT NULL DEFAULT 3,
  gezeigt_at  timestamptz
);
CREATE INDEX IF NOT EXISTS werkstatt_ideen_offen_idx ON werkstatt_ideen (id) WHERE gezeigt_at IS NULL;
ALTER TABLE werkstatt_ideen ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON werkstatt_ideen FROM anon, authenticated;
