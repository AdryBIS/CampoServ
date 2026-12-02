-- Arregla: permission denied for table plantas
grant select, insert, update, delete on public.plantas to authenticated;
grant select, insert, update, delete on public.ordenes to authenticated;
grant select, insert, update, delete on public.evidencias to authenticated;
grant select, update on public.perfiles to authenticated;
grant usage on schema public to authenticated;
