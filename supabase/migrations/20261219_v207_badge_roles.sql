-- v207: Rollen-Abzeichen (Krone, Schild ...) fuer Chat, Live und Anrufe.
--
-- Chat (chat_messages.user_id, v205) und LiveKit (Token-Identitaet) tragen
-- die Anmelde-Kennung (auth.users.id). Bei aelteren Profilen ist das nicht
-- profiles.id, sondern profiles.auth_uid -- und auth_uid ist privat (v205).
-- badge_roles() beantwortet deshalb nur: "Hat diese Kennung eine Team-Rolle,
-- und welche?" Mitglieder, unbekannte Kennungen und alle anderen Spalten
-- bleiben verborgen. Hoechstens 200 Kennungen je Aufruf.
-- Mehrfach ausfuehrbar.

CREATE OR REPLACE FUNCTION public.badge_roles(p_ids uuid[])
RETURNS TABLE (id uuid, role text)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT DISTINCT ON (q.id) q.id, r.canon
  FROM unnest((COALESCE(p_ids, ARRAY[]::uuid[]))[1:200]) AS q(id)
  JOIN public.profiles p ON (p.id = q.id OR p.auth_uid = q.id)
  CROSS JOIN LATERAL (
    SELECT regexp_replace(lower(btrim(COALESCE(p.role, ''))), '[[:space:]-]+', '_', 'g') AS canon
  ) r
  WHERE r.canon IN ('root_admin', 'admin', 'moderator', 'content_editor')
  ORDER BY q.id, (p.id = q.id) DESC
$$;

REVOKE ALL ON FUNCTION public.badge_roles(uuid[]) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.badge_roles(uuid[]) TO anon, authenticated, service_role;
