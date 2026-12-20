-- v239: Release sofort an alle statt gestaffelt (5/25/50/100 %).
-- Mehrfach ausfuehrbar. Der Admin kann den Schalter im Update-Center umlegen.
ALTER TABLE public.app_config ADD COLUMN IF NOT EXISTS rollout_immediate boolean
  NOT NULL DEFAULT false;

UPDATE public.app_config SET rollout_immediate = true
 WHERE platform = 'android' AND rollout_immediate IS DISTINCT FROM true;
