-- v151: People the leader of a live room removed stay out for a while.
-- Written and read only by the worker (service role). Rows expire by their
-- "until" time; nothing is deleted here.

CREATE TABLE IF NOT EXISTS public.live_room_bans (
  room_name   TEXT        NOT NULL,
  identity    TEXT        NOT NULL,
  until       TIMESTAMPTZ NOT NULL,
  by_identity TEXT,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY (room_name, identity)
);

CREATE INDEX IF NOT EXISTS idx_live_room_bans_until
  ON public.live_room_bans (until);

-- No policies: anon and authenticated users can neither read nor write.
ALTER TABLE public.live_room_bans ENABLE ROW LEVEL SECURITY;

-- Who muted whom in a live room. A mute by the team (admin, moderator) is
-- lifted by the team only. A mute holds until "until" (2 hours), also when
-- the person leaves and joins again. Written and read only by the worker.
CREATE TABLE IF NOT EXISTS public.live_room_mutes (
  room_name   TEXT        NOT NULL,
  identity    TEXT        NOT NULL,
  by_identity TEXT,
  by_staff    BOOLEAN     NOT NULL DEFAULT false,
  until       TIMESTAMPTZ NOT NULL DEFAULT (now() + interval '2 hours'),
  created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY (room_name, identity)
);

ALTER TABLE public.live_room_mutes ENABLE ROW LEVEL SECURITY;

-- Safe to run again on a database that has the table without "until".
ALTER TABLE public.live_room_mutes
  ADD COLUMN IF NOT EXISTS until TIMESTAMPTZ NOT NULL DEFAULT (now() + interval '2 hours');

CREATE INDEX IF NOT EXISTS idx_live_room_mutes_until
  ON public.live_room_mutes (until);

-- Bans also hold for the network address of a guest (stored as a keyed
-- hash, never the address itself).
ALTER TABLE public.live_room_bans ADD COLUMN IF NOT EXISTS ip_hash TEXT;
CREATE INDEX IF NOT EXISTS idx_live_room_bans_ip
  ON public.live_room_bans (room_name, ip_hash);

-- Last join per person and room: address hash for bans, and whether a
-- guest may speak while the room has bans or mutes. Worker only.
CREATE TABLE IF NOT EXISTS public.live_room_joins (
  room_name  TEXT        NOT NULL,
  identity   TEXT        NOT NULL,
  ip_hash    TEXT,
  may_speak  BOOLEAN     NOT NULL DEFAULT false,
  seen_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY (room_name, identity)
);

CREATE INDEX IF NOT EXISTS idx_live_room_joins_seen
  ON public.live_room_joins (seen_at);

ALTER TABLE public.live_room_joins ENABLE ROW LEVEL SECURITY;

-- Permissions to speak end; guests and anonymous accounts are marked.
ALTER TABLE public.live_room_joins ADD COLUMN IF NOT EXISTS may_speak_until TIMESTAMPTZ;
ALTER TABLE public.live_room_joins ADD COLUMN IF NOT EXISTS untrusted BOOLEAN NOT NULL DEFAULT false;
CREATE INDEX IF NOT EXISTS idx_live_room_joins_ip
  ON public.live_room_joins (room_name, ip_hash);
