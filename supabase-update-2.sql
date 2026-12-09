-- Haushaltskasse – Update 2: Budgets, Verlauf, Start-/Fälligkeitsmonat
-- Läuft auf einer bestehenden Installation (supabase-setup.sql) und kann mehrfach ausgeführt werden.

-- 1) Neue Felder an Ausgaben -------------------------------------------------
alter table public.items add column if not exists starts text check (starts ~ '^[0-9]{4}-[0-9]{2}$');  -- erster Monat
alter table public.items add column if not exists due    text check (due    ~ '^[0-9]{4}-[0-9]{2}$');  -- nächste Fälligkeit (seltene Zahlungen)
alter table public.items add column if not exists budget boolean not null default false;                -- Ausgaben dafür werden erfasst

-- 2) Wer ist wer? (für „Wer hat was geändert“) --------------------------------
alter table public.allowed_users add column if not exists person text check (person in ('a', 'b'));

create or replace function public.current_person()
returns text language sql stable security definer set search_path = public as $$
  select coalesce(
    (select person from public.allowed_users where lower(email) = lower(auth.jwt() ->> 'email')),
    auth.jwt() ->> 'email');
$$;
grant execute on function public.current_person() to authenticated;

-- 3) Erfasste Ausgaben (z. B. Wocheneinkauf) -----------------------------------
create table if not exists public.expenses (
  id          text primary key,
  item_id     text not null,
  amount      numeric(12,2) not null check (amount > 0),
  spent_on    date not null default current_date,
  note        text,
  created_by  text default public.current_person(),
  created_at  timestamptz not null default now()
);
alter table public.expenses enable row level security;
drop policy if exists "nur erlaubte Nutzer" on public.expenses;
create policy "nur erlaubte Nutzer" on public.expenses
  for all to authenticated using (public.is_allowed()) with check (public.is_allowed());
revoke all on public.expenses from anon;
grant select, insert, update, delete on public.expenses to authenticated;
alter table public.expenses replica identity full;

-- 4) Änderungsverlauf ---------------------------------------------------------
create table if not exists public.activity (
  id    bigint generated always as identity primary key,
  at    timestamptz not null default now(),
  who   text,
  tbl   text not null,
  op    text not null,
  old   jsonb,
  new   jsonb
);
alter table public.activity enable row level security;
drop policy if exists "nur erlaubte Nutzer lesen" on public.activity;
create policy "nur erlaubte Nutzer lesen" on public.activity
  for select to authenticated using (public.is_allowed());
revoke all on public.activity from anon;
grant select on public.activity to authenticated;

create or replace function public.log_change()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  insert into public.activity (who, tbl, op, old, new)
  values (public.current_person(), TG_TABLE_NAME, TG_OP,
          case when TG_OP <> 'INSERT' then to_jsonb(OLD) end,
          case when TG_OP <> 'DELETE' then to_jsonb(NEW) end);
  return coalesce(NEW, OLD);
end $$;

drop trigger if exists log_items on public.items;
create trigger log_items after insert or update or delete on public.items
  for each row execute function public.log_change();
drop trigger if exists log_settings on public.settings;
create trigger log_settings after update on public.settings
  for each row when (old.data is distinct from new.data) execute function public.log_change();
drop trigger if exists log_expenses on public.expenses;
create trigger log_expenses after insert or update or delete on public.expenses
  for each row execute function public.log_change();

-- 5) Live-Sync ---------------------------------------------------------------
do $$
begin
  begin alter publication supabase_realtime add table public.expenses; exception when duplicate_object then null; end;
end $$;
