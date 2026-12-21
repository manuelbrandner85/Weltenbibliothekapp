-- v260: the list of phones for messages can be renewed again, and links in
-- the database that no longer exist point to a working page.
-- Idempotent, deletes nothing.

-- user_devices has last_seen_at, but no updated_at.
CREATE OR REPLACE FUNCTION public.user_devices_touch()
RETURNS trigger LANGUAGE plpgsql SET search_path = '' AS $fn$
BEGIN
  NEW.last_seen_at := now();
  RETURN NEW;
END
$fn$;

DO $$
BEGIN
  IF to_regclass('public.user_devices') IS NOT NULL THEN
    DROP TRIGGER IF EXISTS user_devices_last_seen ON public.user_devices;
    CREATE TRIGGER user_devices_last_seen
      BEFORE UPDATE ON public.user_devices
      FOR EACH ROW EXECUTE FUNCTION public.user_devices_touch();

    DROP POLICY IF EXISTS user_devices_read_own ON public.user_devices;
    CREATE POLICY user_devices_read_own ON public.user_devices
      FOR SELECT USING (profile_id = (SELECT auth.uid()));
    -- Only the worker (service_role) uses this table.
    REVOKE SELECT ON public.user_devices FROM anon, authenticated;
  END IF;

  IF to_regclass('public.archive_videos') IS NOT NULL THEN
    UPDATE public.archive_videos SET
      youtube_video_id = '7ZGgqnl_9xQ',
      youtube_title = 'Trainiere dich, unerschütterlich zu bleiben | Carl Jung über inneren Frieden und mentale Stärke',
      thumbnail_url = 'https://i.ytimg.com/vi/7ZGgqnl_9xQ/hqdefault.jpg'
    WHERE youtube_video_id = 'Ly_zcWtSKJY'
      AND NOT EXISTS (SELECT 1 FROM public.archive_videos WHERE youtube_video_id = '7ZGgqnl_9xQ');
  END IF;

  IF to_regclass('public.ursprung_topics') IS NOT NULL THEN
    UPDATE public.ursprung_topics SET
      source_label = 'Stanford Encyclopedia of Philosophy',
      source_url = 'https://plato.stanford.edu/entries/qm/'
    WHERE source_url = 'https://home.cern/science/physics/quantum-mechanics';
    UPDATE public.ursprung_topics SET
      source_label = 'UNESCO: Göbekli Tepe',
      source_url = 'https://whc.unesco.org/en/list/1572'
    WHERE source_url = 'https://www.dainst.org/forschung/projekte/-/project-display/30901';
  END IF;

  IF to_regclass('public.tresor_entries') IS NOT NULL THEN
    UPDATE public.tresor_entries SET url = 'https://www.archives.gov/atlanta/highlights/tuskegee'
    WHERE url = 'https://www.archives.gov/atlanta/exhibits/item470-exh.html';
  END IF;
END
$$;
