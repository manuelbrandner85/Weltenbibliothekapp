-- v376: small state for the Telegram chat menu that the worker reposts every
-- two hours (template + id of its last copy). Only the service role uses it.
create table if not exists public.telegram_status (
  schluessel text primary key,
  wert jsonb not null default '{}'::jsonb,
  geaendert timestamptz not null default now()
);
alter table public.telegram_status enable row level security;
revoke all on public.telegram_status from anon, authenticated;
