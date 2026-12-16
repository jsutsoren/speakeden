create table if not exists public.site_settings (
  id boolean primary key default true check (id is true),
  settings jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.site_settings enable row level security;

grant select on public.site_settings to anon, authenticated;
grant insert, update on public.site_settings to authenticated;

drop policy if exists "Anyone can read site settings" on public.site_settings;
create policy "Anyone can read site settings"
  on public.site_settings for select
  using (true);

create or replace function public.is_morar_creator()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from auth.identities as identity
    where identity.user_id = (select auth.uid())
      and identity.provider = 'github'
      and identity.provider_id = '369671363'
  );
$$;

revoke all on function public.is_morar_creator() from public;
grant execute on function public.is_morar_creator() to authenticated;

drop policy if exists "Only Morar creator can add site settings" on public.site_settings;
create policy "Only Morar creator can add site settings"
  on public.site_settings for insert
  to authenticated
  with check ((select public.is_morar_creator()));

drop policy if exists "Only Morar creator can edit site settings" on public.site_settings;
create policy "Only Morar creator can edit site settings"
  on public.site_settings for update
  to authenticated
  using ((select public.is_morar_creator()))
  with check ((select public.is_morar_creator()));

create or replace function public.set_site_settings_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists set_site_settings_updated_at on public.site_settings;
create trigger set_site_settings_updated_at
  before update on public.site_settings
  for each row execute function public.set_site_settings_updated_at();

insert into public.site_settings (id, settings)
values (
  true,
  '{
    "brand": "Morar",
    "headline": "Spanish for the life you’re building.",
    "navButton": "Start learning",
    "heroButton": "Try your first lesson",
    "bottomButton": "Find your first lesson",
    "green": "#214f40",
    "paper": "#f6f4ec",
    "radius": 0
  }'::jsonb
)
on conflict (id) do nothing;

do $$
begin
  if not exists (
    select 1
    from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'site_settings'
  ) then
    alter publication supabase_realtime add table public.site_settings;
  end if;
end;
$$;
