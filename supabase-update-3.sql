-- Haushaltskasse – Update 3: Abbuchungstag (genauer Tag oder Zeitraum)
-- Kann mehrfach ausgeführt werden.
alter table public.items add column if not exists day text
  check (day ~ '^([1-9]|[12][0-9]|3[01])(-([1-9]|[12][0-9]|3[01]))?$');   -- z. B. '15' oder '1-3'
