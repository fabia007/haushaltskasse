-- Haushaltskasse – Update 4: seltene Zahlungen monatlich zurücklegen (sonst voll im Zahlungsmonat)
-- Kann mehrfach ausgeführt werden.
alter table public.items add column if not exists reserve boolean not null default false;
