-- v204: article alerts ("notify me" bell) for all four worlds.
-- Before, world_subscriptions only accepted materie and energie.

DO $$
DECLARE c record;
BEGIN
  FOR c IN
    SELECT con.conname
      FROM pg_constraint con
     WHERE con.conrelid = 'public.world_subscriptions'::regclass
       AND con.contype = 'c'
       AND pg_get_constraintdef(con.oid) ILIKE '%world%'
  LOOP
    EXECUTE format('ALTER TABLE public.world_subscriptions DROP CONSTRAINT %I', c.conname);
  END LOOP;
END $$;

ALTER TABLE public.world_subscriptions
  ADD CONSTRAINT world_subscriptions_world_check
  CHECK (world IN ('materie', 'energie', 'vorhang', 'ursprung'));

-- The push title names the right world for all four.
CREATE OR REPLACE FUNCTION public.fn_notify_new_article() RETURNS TRIGGER
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE v_uid UUID;
BEGIN
  IF NOT (NEW.is_published = TRUE
          AND (TG_OP = 'INSERT' OR (TG_OP = 'UPDATE' AND (OLD.is_published IS DISTINCT FROM TRUE))))
  THEN RETURN NEW; END IF;

  FOR v_uid IN
    SELECT ws.user_id FROM world_subscriptions ws
     WHERE ws.world = NEW.world
       AND ws.user_id IS DISTINCT FROM NEW.user_id
  LOOP
    PERFORM fn_insert_notification_both(
      v_uid, 'system',
      '📰 Neuer Artikel · ' || CASE NEW.world
        WHEN 'energie'  THEN 'Energie'
        WHEN 'vorhang'  THEN 'Vorhang'
        WHEN 'ursprung' THEN 'Ursprung'
        ELSE 'Materie' END,
      COALESCE(NEW.title, 'Neuer Artikel verfügbar'),
      jsonb_build_object('type','new_article','article_id',NEW.id,'world',NEW.world)
    );
  END LOOP;
  RETURN NEW;
END;
$$;
