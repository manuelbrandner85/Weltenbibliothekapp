-- MIGRATION v142 -- Beitraege, Likes und Kommentare der Community
--
-- 1) Beitraege in allen vier Welten erlauben (bisher nur Materie und Energie).
-- 2) Der Kommentar-Trigger aus v46 las eine Spalte, die es in community_posts
--    nicht gibt, und brach damit jedes Speichern eines Beitrags ab.
-- 3) Kommentare bekommen eine eigene Tabelle.
-- 4) Die Zaehler folgen immer den echten Zeilen.
--
-- Loescht keine Daten. Idempotent.

alter table public.community_posts
  drop constraint if exists community_posts_world_check;
alter table public.community_posts
  add constraint community_posts_world_check
  check (world in ('materie', 'energie', 'vorhang', 'ursprung')) not valid;

drop trigger if exists trg_community_post_comment on public.community_posts;

create table if not exists public.community_post_comments (
  id         uuid primary key default gen_random_uuid(),
  post_id    uuid not null references public.community_posts(id) on delete cascade,
  user_id    uuid not null references auth.users(id) on delete cascade,
  username   text not null,
  content    text not null check (char_length(content) between 1 and 4000),
  created_at timestamptz not null default now()
);
create index if not exists idx_community_post_comments_post
  on public.community_post_comments (post_id, created_at);

alter table public.community_post_comments enable row level security;

drop policy if exists community_post_comments_read on public.community_post_comments;
create policy community_post_comments_read on public.community_post_comments
  for select using (true);
drop policy if exists community_post_comments_insert on public.community_post_comments;
create policy community_post_comments_insert on public.community_post_comments
  for insert with check (auth.uid() = user_id);
drop policy if exists community_post_comments_delete on public.community_post_comments;
create policy community_post_comments_delete on public.community_post_comments
  for delete using (auth.uid() = user_id);

grant select on public.community_post_comments to anon;
revoke insert, update on public.community_post_comments from anon, authenticated;
grant select, delete on public.community_post_comments to authenticated;
grant insert (post_id, user_id, content) on public.community_post_comments to authenticated;

-- Der Name kommt immer aus dem Profil, nie vom Geraet.
create or replace function public.set_community_post_comment_name()
returns trigger
language plpgsql security definer set search_path = public, pg_temp as $$
begin
  new.username := coalesce(
    (select nullif(trim(username), '') from public.profiles where id = new.user_id),
    'Jemand'
  );
  return new;
end;
$$;

drop trigger if exists trg_community_post_comment_name on public.community_post_comments;
create trigger trg_community_post_comment_name
  before insert on public.community_post_comments
  for each row execute function public.set_community_post_comment_name();

create or replace function public.notify_on_community_post_like()
returns trigger
language plpgsql security definer set search_path = public, pg_temp as $$
declare
  v_post   uuid := case when tg_op = 'DELETE' then old.post_id else new.post_id end;
  v_author uuid;
  v_name   text;
begin
  update public.community_posts
     set likes_count = (select count(*) from public.community_post_likes where post_id = v_post)
   where id = v_post
  returning user_id into v_author;

  if tg_op = 'INSERT' and v_author is not null and v_author is distinct from new.user_id then
    select username into v_name from public.profiles where id = new.user_id;
    insert into public.notification_queue (user_id, title, body, data)
    values (
      v_author,
      'Neues Like',
      coalesce(v_name, 'Jemand') || ' mag deinen Beitrag',
      jsonb_build_object('type', 'like', 'post_id', v_post, 'from_user_id', new.user_id)
    );
  end if;
  return null;
end;
$$;

drop trigger if exists trg_community_post_like on public.community_post_likes;
create trigger trg_community_post_like
  after insert or delete on public.community_post_likes
  for each row execute function public.notify_on_community_post_like();

create or replace function public.notify_on_community_post_comment()
returns trigger
language plpgsql security definer set search_path = public, pg_temp as $$
declare
  v_post   uuid := case when tg_op = 'DELETE' then old.post_id else new.post_id end;
  v_author uuid;
begin
  update public.community_posts
     set comments_count = (select count(*) from public.community_post_comments where post_id = v_post)
   where id = v_post
  returning user_id into v_author;

  if tg_op = 'INSERT' and v_author is not null and v_author is distinct from new.user_id then
    insert into public.notification_queue (user_id, title, body, data)
    values (
      v_author,
      'Neuer Kommentar',
      new.username || ' hat deinen Beitrag kommentiert',
      jsonb_build_object('type', 'comment', 'post_id', v_post, 'from_user_id', new.user_id)
    );
  end if;
  return null;
end;
$$;

drop trigger if exists trg_community_post_comment_count on public.community_post_comments;
create trigger trg_community_post_comment_count
  after insert or delete on public.community_post_comments
  for each row execute function public.notify_on_community_post_comment();
