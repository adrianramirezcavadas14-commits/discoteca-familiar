-- =====================================================================
-- Nuestra discoteca familiar · Álbumes favoritos (estrella en la ficha del disco)
-- Proyecto Supabase: ravnuggmkypkrcfgfeip (el mismo de la biblioteca), esquema public.
-- Seguro de ejecutar varias veces; no borra ni cambia datos existentes.
-- =====================================================================
create table if not exists public.disc_favorites (
  id          uuid primary key default gen_random_uuid(),
  person      text not null check (person in ('Papá', 'Mamá', 'María', 'Adrián')),
  disc_key    text not null check (char_length(disc_key) between 1 and 600),
  album       text not null default '' check (char_length(album) <= 300),
  artist      text not null default '' check (char_length(artist) <= 300),
  category    text check (category is null or char_length(category) <= 40),
  cover       text check (cover is null or char_length(cover) <= 2000),
  owners      text[] not null default '{}',
  created_at  timestamptz not null default now(),
  -- Adrián solo puede tener como favoritos discos que sean suyos
  constraint disc_favorites_adrian_suyos check (person <> 'Adrián' or 'Adrián' = any (owners))
);
create unique index if not exists disc_favorites_uniq on public.disc_favorites (person, disc_key);

alter table public.disc_favorites enable row level security;
do $$ begin
  if not exists (select 1 from pg_policies where schemaname = 'public' and tablename = 'disc_favorites' and policyname = 'disc_favorites_familia') then
    create policy disc_favorites_familia on public.disc_favorites for all to anon, authenticated using (true) with check (true);
  end if;
end $$;
grant select, insert, update, delete on public.disc_favorites to anon, authenticated;
notify pgrst, 'reload schema';
