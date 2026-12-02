-- CampoServ — roles + datos semilla (listo para Run)
-- Laura / Miguel / Ana

update public.perfiles
set rol = 'coordinador', nombre = 'Laura Méndez', correo = 'laura.coordinadora@sinsa.demo'
where id = '40294f6e-f390-4a71-a251-cfd847bc7f12';

update public.perfiles
set rol = 'tecnico', nombre = 'Miguel Torres', correo = 'miguel.tecnico@sinsa.demo'
where id = 'f94284a8-44a6-43ae-a224-02d89e56ddfe';

update public.perfiles
set rol = 'tecnico', nombre = 'Ana Ruiz', correo = 'ana.tecnica@sinsa.demo'
where id = '83d5540a-6a36-4e56-90ac-783fe81e51e5';

delete from public.evidencias;
delete from public.ordenes;
delete from public.plantas;

insert into public.plantas (nombre, cliente, correo_contacto, direccion, latitud, longitud) values
('Planta Complejo Industrial', 'Lear Corporation', 'contacto.demo@example.com',
 'Complejo Industrial Chihuahua, Chihuahua, Chih.', 28.6925, -106.1230),
('Parque Industrial El Saucito', 'Delphi Technologies', 'contacto.demo@example.com',
 'Parque Industrial El Saucito, Chihuahua, Chih.', 28.6708, -106.1410),
('Parque Industrial Las Américas', 'Foxconn Chihuahua', 'contacto.demo@example.com',
 'Parque Industrial Las Américas, Chihuahua, Chih.', 28.7120, -106.0850),
('Parque Industrial Sur', 'Honeywell', 'contacto.demo@example.com',
 'Parque Industrial Sur, Chihuahua, Chih.', 28.5980, -106.0880),
('Demo geocerca local', 'SINSA Demo', 'adriana.utchbis@gmail.com',
 'Centro de Chihuahua, Chihuahua, Chih.', 28.6353, -106.0889);

insert into public.ordenes (
  planta_id, tecnico_id, descripcion, fecha_programada, estado,
  clima_disponible, clima_temp_max, clima_temp_min, clima_prob_lluvia
)
select p.id, t.tecnico_id, t.descripcion, t.fecha, t.estado, t.clima_ok, t.tmax, t.tmin, t.lluvia
from (
  values
    (1, 'f94284a8-44a6-43ae-a224-02d89e56ddfe'::uuid, 'Mantenimiento preventivo a unidades de aire acondicionado zona oficinas.', current_date + 1, 'ASIGNADA'::public.orden_estado, true, 28::float8, 8::float8, 10::float8),
    (2, '83d5540a-6a36-4e56-90ac-783fe81e51e5'::uuid, 'Revisión de compresor industrial línea 3.', current_date + 2, 'ASIGNADA', true, 30, 10, 5),
    (3, 'f94284a8-44a6-43ae-a224-02d89e56ddfe'::uuid, 'Inspección de subestación y tableros.', current_date, 'ASIGNADA', true, 27, 7, 20),
    (4, '83d5540a-6a36-4e56-90ac-783fe81e51e5'::uuid, 'Cambio de filtros HVAC nave A.', current_date - 1, 'EN_SITIO', true, 26, 6, 15),
    (1, 'f94284a8-44a6-43ae-a224-02d89e56ddfe'::uuid, 'Reparación de fuga en sistema de enfriamiento.', current_date - 2, 'EN_SITIO', false, null, null, null),
    (2, '83d5540a-6a36-4e56-90ac-783fe81e51e5'::uuid, 'Servicio correctivo motor ventilador.', current_date - 5, 'COMPLETADA', true, 24, 5, 0),
    (3, 'f94284a8-44a6-43ae-a224-02d89e56ddfe'::uuid, 'Calibración de sensores de temperatura.', current_date - 7, 'COMPLETADA', true, 22, 4, 40),
    (5, 'f94284a8-44a6-43ae-a224-02d89e56ddfe'::uuid, 'Orden demo para prueba de check-in en la revisión.', current_date, 'ASIGNADA', true, 29, 9, 10)
) as t(ord, tecnico_id, descripcion, fecha, estado, clima_ok, tmax, tmin, lluvia)
join (
  select id, row_number() over (order by created_at) as rn from public.plantas
) p on p.rn = t.ord;

update public.ordenes
set hora_llegada = now() - interval '2 hours',
    lat_llegada = 28.5980,
    lng_llegada = -106.0880
where estado = 'EN_SITIO';

update public.ordenes
set hora_llegada = now() - interval '1 day',
    hora_cierre = now() - interval '20 hours',
    lat_llegada = 28.6708,
    lng_llegada = -106.1410,
    notas = 'Trabajo concluido sin hallazgos críticos. Se dejó área limpia.'
where estado = 'COMPLETADA';
