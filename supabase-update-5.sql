-- Haushaltskasse – Update 5: Rücklagen (z. B. Heizöl). Kann mehrfach ausgeführt werden.
alter table public.items add column if not exists pot jsonb;   -- { start, at, goal }: Stand beim Eintragen, Datum, Ziel
