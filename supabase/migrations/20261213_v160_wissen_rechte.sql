-- The indexer writes with the service role. New tables no longer get this
-- right by default, so it is granted here. Safe to run again.
GRANT SELECT, INSERT, UPDATE, DELETE ON
  public.wissen_quellen, public.wissen_begriffe, public.wissen_fundstellen,
  public.wissen_verbindungen, public.wissen_luecken, public.wissen_index_stand
  TO service_role;

DO $$
DECLARE
  s TEXT;
BEGIN
  FOR s IN
    SELECT pg_get_serial_sequence('public.' || t, 'id')
    FROM unnest(ARRAY['wissen_quellen', 'wissen_begriffe', 'wissen_luecken']) AS t
    WHERE EXISTS (
      SELECT 1 FROM information_schema.columns c
      WHERE c.table_schema = 'public' AND c.table_name = t AND c.column_name = 'id')
  LOOP
    IF s IS NOT NULL THEN
      EXECUTE format('GRANT USAGE, SELECT ON SEQUENCE %s TO service_role', s);
    END IF;
  END LOOP;
END $$;

NOTIFY pgrst, 'reload schema';
