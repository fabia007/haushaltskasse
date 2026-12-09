-- Haushaltskasse – Update 6: Abos und Verträge mit Kündigungsfrist. Kann mehrfach ausgeführt werden.
alter table public.items add column if not exists sub jsonb;   -- { until: Verlängerungsdatum, term: Monate, notice: '0'|'7d'|'14d'|'1m'|'3m' }
