-- Haushaltskasse – Supabase Setup
-- Im Supabase-Dashboard: SQL Editor -> New query -> alles einfügen -> Run.
-- VORHER unten die zwei E-Mail-Adressen eintragen (Abschnitt 5).

-- 1) Tabellen ---------------------------------------------------------------

create table if not exists public.settings (
  id          int primary key default 1 check (id = 1),   -- genau eine Zeile
  data        jsonb not null default '{}'::jsonb,         -- Namen, Einkommen, Aufteilung
  updated_at  timestamptz not null default now()
);

create table if not exists public.items (
  id          text primary key,
  name        text not null,
  amount      numeric(12,2) not null default 0,
  months      int not null default 1 check (months in (1, 3, 6, 12)),  -- Intervall in Monaten
  category    text,
  payer       text not null default 'a' check (payer in ('a', 'b', 'joint')),
  split       text not null default 'default' check (split in ('default', 'equal', 'income', 'a', 'b')),
  ends        text check (ends ~ '^[0-9]{4}-[0-9]{2}$'),   -- letzter Monat (JJJJ-MM), danach abbezahlt
  day         text check (day ~ '^([1-9]|[12][0-9]|3[01])(-([1-9]|[12][0-9]|3[01]))?$'),   -- Abbuchungstag '15' oder Zeitraum '1-3'
  reserve     boolean not null default false,   -- seltene Zahlung monatlich zurücklegen statt voll im Zahlungsmonat
  pot         jsonb,   -- Rücklage: { start, at, goal }
  sub         jsonb,   -- Abo: { until, term, notice }
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

-- Wer darf rein? Nur diese E-Mail-Adressen.
create table if not exists public.allowed_users (
  email text primary key
);

-- 2) Prüffunktion -----------------------------------------------------------

create or replace function public.is_allowed()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.allowed_users
    where lower(email) = lower(auth.jwt() ->> 'email')
  );
$$;

-- 3) Row Level Security: ohne Login bzw. mit fremdem Login -> kein Zugriff --

alter table public.settings      enable row level security;
alter table public.items         enable row level security;
alter table public.allowed_users enable row level security;   -- keine Policy = niemand liest sie über die API

drop policy if exists "nur erlaubte Nutzer" on public.settings;
create policy "nur erlaubte Nutzer" on public.settings
  for all to authenticated
  using (public.is_allowed()) with check (public.is_allowed());

drop policy if exists "nur erlaubte Nutzer" on public.items;
create policy "nur erlaubte Nutzer" on public.items
  for all to authenticated
  using (public.is_allowed()) with check (public.is_allowed());

-- API-Zugriff nur für angemeldete Nutzer (RLS filtert zusätzlich)
revoke all on public.settings, public.items, public.allowed_users from anon;
grant select, insert, update, delete on public.settings, public.items to authenticated;
grant execute on function public.is_allowed() to authenticated;

-- 4) Live-Sync zwischen euren Handys ----------------------------------------

alter table public.items replica identity full;
alter table public.settings replica identity full;
do $$
begin
  begin alter publication supabase_realtime add table public.items;    exception when duplicate_object then null; end;
  begin alter publication supabase_realtime add table public.settings; exception when duplicate_object then null; end;
end $$;

-- 5) Startdaten – HIER EURE E-MAILS EINTRAGEN -------------------------------

insert into public.allowed_users (email) values
  ('deine-mail@example.com'),
  ('ihre-mail@example.com')
on conflict do nothing;

insert into public.settings (id, data) values (1, '{
  "people": [{"name": "Person A", "income": 0}, {"name": "Person B", "income": 0}],
  "splitMode": "equal",
  "customPct": 50
}'::jsonb)
on conflict (id) do nothing;
