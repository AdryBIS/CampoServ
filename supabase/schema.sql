-- CampoServ v1.0 — Esquema + RLS
-- Cómo usarlo: en Supabase → SQL Editor → New query → pegar TODO este archivo → Run

-- Extensiones
create extension if not exists "pgcrypto";

-- Roles
create type public.user_role as enum ('coordinador', 'tecnico');
create type public.orden_estado as enum ('ASIGNADA', 'EN_SITIO', 'COMPLETADA', 'CANCELADA');
create type public.evidencia_etiqueta as enum ('Antes', 'Despues');

-- Perfiles (1:1 con auth.users)
create table public.perfiles (
  id uuid primary key references auth.users (id) on delete cascade,
  nombre text not null,
  correo text not null unique,
  rol public.user_role not null,
  created_at timestamptz not null default now()
);

-- Plantas
create table public.plantas (
  id uuid primary key default gen_random_uuid(),
  nombre text not null,
  cliente text not null,
  correo_contacto text not null,
  direccion text not null,
  latitud double precision not null,
  longitud double precision not null,
  geocerca_metros integer not null default 150,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Órdenes de servicio
create table public.ordenes (
  id uuid primary key default gen_random_uuid(),
  folio text not null default '' unique,
  planta_id uuid not null references public.plantas (id),
  tecnico_id uuid not null references public.perfiles (id),
  descripcion text not null,
  fecha_programada date not null,
  estado public.orden_estado not null default 'ASIGNADA',
  -- Clima (Open-Meteo) guardado al crear
  clima_temp_max double precision,
  clima_temp_min double precision,
  clima_prob_lluvia double precision,
  clima_disponible boolean not null default false,
  -- Check-in
  hora_llegada timestamptz,
  lat_llegada double precision,
  lng_llegada double precision,
  -- Cierre
  hora_cierre timestamptz,
  notas text,
  -- Reporte
  reporte_enviado_en timestamptz,
  -- Cancelación (HU-18 opcional)
  motivo_cancelacion text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index ordenes_tecnico_idx on public.ordenes (tecnico_id);
create index ordenes_estado_idx on public.ordenes (estado);
create index ordenes_fecha_idx on public.ordenes (fecha_programada);

-- Evidencias fotográficas
create table public.evidencias (
  id uuid primary key default gen_random_uuid(),
  orden_id uuid not null references public.ordenes (id) on delete cascade,
  etiqueta public.evidencia_etiqueta not null,
  storage_path text not null,
  created_at timestamptz not null default now()
);

create index evidencias_orden_idx on public.evidencias (orden_id);

-- Folio automático: CS-YYYYMMDD-XXXX
create or replace function public.generar_folio()
returns trigger
language plpgsql
as $$
declare
  seq int;
  fecha text;
begin
  fecha := to_char(timezone('America/Chihuahua', now()), 'YYYYMMDD');
  select count(*) + 1 into seq
  from public.ordenes
  where folio like 'CS-' || fecha || '-%';
  new.folio := 'CS-' || fecha || '-' || lpad(seq::text, 4, '0');
  return new;
end;
$$;

create trigger trg_orden_folio
before insert on public.ordenes
for each row
when (new.folio is null or new.folio = '')
execute function public.generar_folio();

-- updated_at
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger trg_plantas_updated
before update on public.plantas
for each row execute function public.set_updated_at();

create trigger trg_ordenes_updated
before update on public.ordenes
for each row execute function public.set_updated_at();

-- Crear perfil al registrar usuario (el rol se asigna después en BD o vía metadata)
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.perfiles (id, nombre, correo, rol)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'nombre', split_part(new.email, '@', 1)),
    new.email,
    coalesce((new.raw_user_meta_data->>'rol')::public.user_role, 'tecnico')
  );
  return new;
end;
$$;

create trigger on_auth_user_created
after insert on auth.users
for each row execute function public.handle_new_user();

-- Helpers de rol
create or replace function public.mi_rol()
returns public.user_role
language sql
stable
security definer
set search_path = public
as $$
  select rol from public.perfiles where id = auth.uid();
$$;

create or replace function public.es_coordinador()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.perfiles
    where id = auth.uid() and rol = 'coordinador'
  );
$$;

-- =====================
-- ROW LEVEL SECURITY
-- =====================
alter table public.perfiles enable row level security;
alter table public.plantas enable row level security;
alter table public.ordenes enable row level security;
alter table public.evidencias enable row level security;

-- Perfiles
create policy "Ver propio perfil"
  on public.perfiles for select
  using (id = auth.uid() or public.es_coordinador());

create policy "Coordinador actualiza perfiles"
  on public.perfiles for update
  using (public.es_coordinador());

-- Plantas: coordinador todo; técnico solo plantas de sus órdenes
create policy "Coordinador lee plantas"
  on public.plantas for select
  using (public.es_coordinador());

create policy "Tecnico lee plantas de sus ordenes"
  on public.plantas for select
  using (
    public.mi_rol() = 'tecnico'
    and exists (
      select 1 from public.ordenes o
      where o.planta_id = plantas.id and o.tecnico_id = auth.uid()
    )
  );

create policy "Coordinador inserta plantas"
  on public.plantas for insert
  with check (public.es_coordinador());

create policy "Coordinador actualiza plantas"
  on public.plantas for update
  using (public.es_coordinador());

create policy "Coordinador borra plantas"
  on public.plantas for delete
  using (public.es_coordinador());

-- Órdenes
create policy "Coordinador lee todas las ordenes"
  on public.ordenes for select
  using (public.es_coordinador());

create policy "Tecnico lee solo sus ordenes"
  on public.ordenes for select
  using (tecnico_id = auth.uid());

create policy "Coordinador crea ordenes"
  on public.ordenes for insert
  with check (public.es_coordinador());

create policy "Coordinador actualiza ordenes"
  on public.ordenes for update
  using (public.es_coordinador());

create policy "Tecnico actualiza sus ordenes abiertas"
  on public.ordenes for update
  using (
    tecnico_id = auth.uid()
    and estado in ('ASIGNADA', 'EN_SITIO')
  )
  with check (
    tecnico_id = auth.uid()
  );

-- Evidencias
create policy "Coordinador lee evidencias"
  on public.evidencias for select
  using (public.es_coordinador());

create policy "Tecnico lee evidencias de sus ordenes"
  on public.evidencias for select
  using (
    exists (
      select 1 from public.ordenes o
      where o.id = evidencias.orden_id and o.tecnico_id = auth.uid()
    )
  );

create policy "Tecnico inserta evidencias en sus ordenes EN_SITIO"
  on public.evidencias for insert
  with check (
    exists (
      select 1 from public.ordenes o
      where o.id = evidencias.orden_id
        and o.tecnico_id = auth.uid()
        and o.estado = 'EN_SITIO'
    )
  );

create policy "Coordinador inserta evidencias"
  on public.evidencias for insert
  with check (public.es_coordinador());

-- Storage bucket para evidencias
insert into storage.buckets (id, name, public)
values ('evidencias', 'evidencias', true)
on conflict (id) do nothing;

create policy "Autenticados suben evidencias"
  on storage.objects for insert
  to authenticated
  with check (bucket_id = 'evidencias');

create policy "Lectura publica evidencias"
  on storage.objects for select
  to public
  using (bucket_id = 'evidencias');

create policy "Tecnico actualiza sus archivos"
  on storage.objects for update
  to authenticated
  using (bucket_id = 'evidencias');

-- Realtime para el tablero (HU-11)
alter publication supabase_realtime add table public.ordenes;

-- Vista útil: técnicos (para asignar órdenes)
create or replace view public.tecnicos
with (security_invoker = true)
as
select id, nombre, correo
from public.perfiles
where rol = 'tecnico';
