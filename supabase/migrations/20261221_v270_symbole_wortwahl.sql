-- New wording for one meaning in the symbol decoder. The seed (v120) does not
-- touch rows that already exist. Safe to run many times.
UPDATE public.vorhang_symbols
SET meanings = regexp_replace(
      meanings::text,
      'In Verschw(oe|ö)rungs-Narrativen:',
      'In der anderen Version:', 'g')::jsonb
WHERE meanings::text ~ 'In Verschw(oe|ö)rungs-Narrativen:';
