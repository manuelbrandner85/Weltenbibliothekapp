-- v150: Werkstatt -- God Mode und Modul-Werkstatt bauen ueber einen Ablauf.
-- Plan zuerst, Rueckfragen, Vorschau mit Bildern, Livegang erst auf Knopfdruck,
-- Abbrechen und Rueckgaengig. Mehrfach ausfuehrbar.
-- Alles bleibt nur fuer den Worker (service_role) lesbar und schreibbar.

ALTER TABLE godmode_requests ADD COLUMN IF NOT EXISTS kind        text NOT NULL DEFAULT 'code';
ALTER TABLE godmode_requests ADD COLUMN IF NOT EXISTS progress    integer NOT NULL DEFAULT 0;
ALTER TABLE godmode_requests ADD COLUMN IF NOT EXISTS step        text;
ALTER TABLE godmode_requests ADD COLUMN IF NOT EXISTS plan        text;
ALTER TABLE godmode_requests ADD COLUMN IF NOT EXISTS questions   jsonb NOT NULL DEFAULT '[]'::jsonb;
ALTER TABLE godmode_requests ADD COLUMN IF NOT EXISTS answers     jsonb NOT NULL DEFAULT '[]'::jsonb;
ALTER TABLE godmode_requests ADD COLUMN IF NOT EXISTS checks      jsonb NOT NULL DEFAULT '{}'::jsonb;
ALTER TABLE godmode_requests ADD COLUMN IF NOT EXISTS shots       jsonb NOT NULL DEFAULT '[]'::jsonb;
ALTER TABLE godmode_requests ADD COLUMN IF NOT EXISTS images      jsonb NOT NULL DEFAULT '[]'::jsonb;
ALTER TABLE godmode_requests ADD COLUMN IF NOT EXISTS run_id      bigint;
ALTER TABLE godmode_requests ADD COLUMN IF NOT EXISTS branch      text;
ALTER TABLE godmode_requests ADD COLUMN IF NOT EXISTS revert_pr   integer;
ALTER TABLE godmode_requests ADD COLUMN IF NOT EXISTS skip_plan   boolean NOT NULL DEFAULT false;

ALTER TABLE godmode_requests DROP CONSTRAINT IF EXISTS godmode_requests_kind_check;
ALTER TABLE godmode_requests ADD CONSTRAINT godmode_requests_kind_check
  CHECK (kind IN ('code','tool'));

ALTER TABLE godmode_requests DROP CONSTRAINT IF EXISTS godmode_requests_progress_check;
ALTER TABLE godmode_requests ADD CONSTRAINT godmode_requests_progress_check
  CHECK (progress BETWEEN 0 AND 100);

-- planning:          Claude liest den Code und schreibt den Plan
-- awaiting_answers:  Plan oder Rueckfragen warten auf den Admin
-- checking:          Pruefung laeuft (Tests, Bilder, Android)
-- ready:             gruen, Vorschau bereit, wartet auf "Live bringen"
-- cancelled:         vom Admin abgebrochen
-- reverted:          nach dem Livegang rueckgaengig gemacht
ALTER TABLE godmode_requests DROP CONSTRAINT IF EXISTS godmode_requests_status_check;
ALTER TABLE godmode_requests ADD CONSTRAINT godmode_requests_status_check
  CHECK (status IN (
    'queued','planning','awaiting_answers','issue_created','building','checking','paused',
    'ready','pr_open','merged','failed','rejected','cancelled','reverted'
  ));

-- Projektregeln: gelten fuer jeden Bau, in der App pflegbar.
CREATE TABLE IF NOT EXISTS werkstatt_rules (
  id          uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  created_at  timestamptz NOT NULL DEFAULT now(),
  created_by  text NOT NULL DEFAULT 'root-admin',
  rule        text NOT NULL CHECK (char_length(rule) BETWEEN 3 AND 600)
);
ALTER TABLE werkstatt_rules ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON werkstatt_rules FROM anon, authenticated;

-- Angehaengte Bilder: privat, nur Worker und Bau-Ablauf (service_role).
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES ('werkstatt', 'werkstatt', false, 4194304,
        ARRAY['image/jpeg','image/png','image/webp'])
ON CONFLICT (id) DO UPDATE SET public = false,
  file_size_limit = EXCLUDED.file_size_limit,
  allowed_mime_types = EXCLUDED.allowed_mime_types;
