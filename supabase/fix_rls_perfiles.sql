-- Asegura lectura del propio perfil (arregla login web)

drop policy if exists "Ver propio perfil" on public.perfiles;
drop policy if exists "Coordinador lee perfiles" on public.perfiles;

create policy "Authenticated lee su perfil"
  on public.perfiles for select
  to authenticated
  using (id = auth.uid());

create policy "Coordinador lee todos los perfiles"
  on public.perfiles for select
  to authenticated
  using (public.es_coordinador());

grant select, update on public.perfiles to authenticated;
grant select on public.plantas to authenticated;
grant select, insert, update on public.ordenes to authenticated;
grant select, insert on public.evidencias to authenticated;
