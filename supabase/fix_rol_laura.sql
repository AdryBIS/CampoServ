-- Forzar rol de Laura a coordinador y verificar

insert into public.perfiles (id, nombre, correo, rol)
values (
  '40294f6e-f390-4a71-a251-cfd847bc7f12',
  'Laura Méndez',
  'laura.coordinadora@sinsa.demo',
  'coordinador'
)
on conflict (id) do update
set rol = 'coordinador',
    nombre = 'Laura Méndez',
    correo = 'laura.coordinadora@sinsa.demo';

select id, nombre, correo, rol
from public.perfiles
order by correo;
