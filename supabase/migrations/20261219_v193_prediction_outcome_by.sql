-- v193: who resolved a prediction.
-- prediction_outcomes stays read-only for app users (v174). Admins resolve
-- predictions through the worker route /api/predictions/outcome, which
-- writes with the service role and records the admin name here.
ALTER TABLE public.prediction_outcomes
  ADD COLUMN IF NOT EXISTS verified_by text;

ALTER TABLE public.prediction_outcomes ENABLE ROW LEVEL SECURITY;
