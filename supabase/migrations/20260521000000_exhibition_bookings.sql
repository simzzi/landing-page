-- NOFRAME Landing Page — Exhibition booking reservations
-- Matches js/config.js (table: exhibition_bookings) and js/main.js POST payload

-- ---------------------------------------------------------------------------
-- Table
-- ---------------------------------------------------------------------------
create table if not exists public.exhibition_bookings (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  email text not null,
  visit_date date not null,
  message text,
  created_at timestamptz not null default now(),

  constraint exhibition_bookings_name_not_empty
    check (char_length(trim(name)) > 0),
  constraint exhibition_bookings_email_not_empty
    check (char_length(trim(email)) > 0),
  constraint exhibition_bookings_email_format
    check (email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$')
);

comment on table public.exhibition_bookings is
  'NOFRAME exhibition private viewing reservations (landing page CTA form)';

comment on column public.exhibition_bookings.name is 'Visitor full name';
comment on column public.exhibition_bookings.email is 'Contact email';
comment on column public.exhibition_bookings.visit_date is 'Preferred visit date (maps to form field "date")';
comment on column public.exhibition_bookings.message is 'Optional message from visitor';

-- ---------------------------------------------------------------------------
-- Indexes
-- ---------------------------------------------------------------------------
create index if not exists exhibition_bookings_created_at_idx
  on public.exhibition_bookings (created_at desc);

create index if not exists exhibition_bookings_visit_date_idx
  on public.exhibition_bookings (visit_date);

-- ---------------------------------------------------------------------------
-- Row Level Security (anon key INSERT from static site)
-- ---------------------------------------------------------------------------
alter table public.exhibition_bookings enable row level security;

-- Public site: insert only (no read/update/delete for anonymous users)
drop policy if exists "anon_insert_exhibition_bookings" on public.exhibition_bookings;
create policy "anon_insert_exhibition_bookings"
  on public.exhibition_bookings
  for insert
  to anon
  with check (true);

-- Authenticated dashboard users (optional): full read for admins
drop policy if exists "authenticated_select_exhibition_bookings" on public.exhibition_bookings;
create policy "authenticated_select_exhibition_bookings"
  on public.exhibition_bookings
  for select
  to authenticated
  using (true);

-- ---------------------------------------------------------------------------
-- API grants (PostgREST / REST)
-- ---------------------------------------------------------------------------
grant usage on schema public to anon, authenticated;

grant insert on table public.exhibition_bookings to anon;
grant select on table public.exhibition_bookings to authenticated;
