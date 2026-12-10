-- Haushaltskasse – Update 7: Hilfsfunktionen nicht mehr ohne Login aufrufbar. Kann mehrfach ausgeführt werden.
-- is_allowed() und current_person() brauchen angemeldete Nutzer (Zugriffsregeln, created_by), log_change() läuft nur als Trigger.
revoke execute on function public.is_allowed(), public.current_person(), public.log_change() from public, anon;
revoke execute on function public.log_change() from authenticated;
grant execute on function public.is_allowed(), public.current_person() to authenticated;
