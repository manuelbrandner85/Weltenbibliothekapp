-- v230: a notification never stops the message it belongs to.
-- Mentions and answers notify the profile id. Some people have a profile whose
-- id is not their sign-in (profiles.auth_uid holds it). The queue only takes
-- sign-ins, so the insert failed and took the chat message down with it.

-- The queue stores the sign-in; people without one are skipped.
CREATE OR REPLACE FUNCTION public.queue_for_sign_in() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE other uuid;
BEGIN
  IF EXISTS (SELECT 1 FROM auth.users u WHERE u.id = NEW.user_id) THEN
    RETURN NEW;
  END IF;
  SELECT u.id INTO other
    FROM public.profiles p JOIN auth.users u ON u.id = p.auth_uid
   WHERE p.id = NEW.user_id LIMIT 1;
  IF other IS NULL THEN RETURN NULL; END IF;
  NEW.user_id := other;
  RETURN NEW;
END $$;
REVOKE ALL ON FUNCTION public.queue_for_sign_in() FROM PUBLIC, anon, authenticated;

DO $$
BEGIN
  IF to_regclass('public.notification_queue') IS NULL THEN RETURN; END IF;
  DROP TRIGGER IF EXISTS aa_queue_for_sign_in ON public.notification_queue;
  CREATE TRIGGER aa_queue_for_sign_in BEFORE INSERT ON public.notification_queue
    FOR EACH ROW EXECUTE FUNCTION public.queue_for_sign_in();
END $$;

-- Both stores on their own: one that fails does not stop the other, and
-- neither stops what caused the notification.
CREATE OR REPLACE FUNCTION public.fn_insert_notification_both(
  p_user_id uuid, p_type text, p_title text, p_body text, p_data jsonb
) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, pg_temp AS $$
BEGIN
  BEGIN
    INSERT INTO public.notifications (user_id, type, title, body, data)
    VALUES (p_user_id, p_type, p_title, p_body, p_data)
    ON CONFLICT DO NOTHING;
  EXCEPTION WHEN OTHERS THEN
    RAISE WARNING 'notification not stored: %', SQLSTATE;
  END;
  BEGIN
    INSERT INTO public.notification_queue (user_id, title, body, data)
    VALUES (p_user_id, p_title, p_body, p_data);
  EXCEPTION WHEN OTHERS THEN
    RAISE WARNING 'notification not queued: %', SQLSTATE;
  END;
END $$;
REVOKE ALL ON FUNCTION public.fn_insert_notification_both(uuid, text, text, text, jsonb)
  FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.fn_insert_notification_both(uuid, text, text, text, jsonb)
  TO service_role;
