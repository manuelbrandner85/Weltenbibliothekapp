-- v192: Live-Ansicht laufender Update-Downloads (Weltenbibliothek 7.0, Nr. 25).
-- Erweitert die anonymen update_reports um eine zufaellige Lauf-Kennung
-- (neu je Update, ohne Bezug zu Nutzer oder Geraet) und Fortschrittsstufen.
-- Mehrfach ausfuehrbar. Die App darf weiter nur einfuegen, nicht lesen.

ALTER TABLE public.update_reports ADD COLUMN IF NOT EXISTS run_id uuid;
ALTER TABLE public.update_reports ADD COLUMN IF NOT EXISTS progress smallint;

DO $$
DECLARE c record;
BEGIN
  -- Alte CHECKs auf outcome/progress entfernen (Name kann je nach Anlage abweichen).
  FOR c IN
    SELECT conname FROM pg_constraint
    WHERE conrelid = 'public.update_reports'::regclass
      AND contype = 'c'
      AND (pg_get_constraintdef(oid) ILIKE '%outcome%'
           OR pg_get_constraintdef(oid) ILIKE '%progress%')
  LOOP
    EXECUTE format('ALTER TABLE public.update_reports DROP CONSTRAINT %I', c.conname);
  END LOOP;
END $$;

ALTER TABLE public.update_reports ADD CONSTRAINT update_reports_outcome_check
  CHECK (outcome IN ('installed','download_failed','verify_failed','install_failed',
                     'permission_missing','manifest_invalid',
                     'download_started','download_progress'));
ALTER TABLE public.update_reports ADD CONSTRAINT update_reports_progress_check
  CHECK (progress IS NULL OR progress BETWEEN 0 AND 100);

CREATE INDEX IF NOT EXISTS update_reports_live_idx
  ON public.update_reports (created_at DESC) WHERE run_id IS NOT NULL;

-- RLS bleibt wie in v179: nur INSERT fuer anon/authenticated, kein Lesen.
ALTER TABLE public.update_reports ENABLE ROW LEVEL SECURITY;
REVOKE SELECT, UPDATE, DELETE ON public.update_reports FROM anon, authenticated;
GRANT INSERT ON public.update_reports TO anon, authenticated;
