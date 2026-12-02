# CampoServ v1.0 — SINSA

Sistema de gestión de servicio técnico en campo para **Servicios Industriales del Norte (SINSA)**, Chihuahua.

- **Panel web** (coordinadora): plantas con geocerca, órdenes con clima, tablero en tiempo real, reporte por correo.
- **App Android** (técnico): órdenes asignadas, check-in por geocerca 150 m, fotos Antes/Después y cierre.

Costo de infraestructura del piloto: **$0** (solo capas gratuitas sin tarjeta).

## Arquitectura

```
[ Coordinadora ]                    [ Técnico Android ]
   Panel web  --------------------->  App Flutter (APK)
       |                                    |
       +-------- Supabase Auth -------------+
                    |
         PostgreSQL + RLS + Storage + Realtime
                    |
    Nominatim | Open-Meteo | OSM tiles | Brevo (correo)
```

## Stack

| Capa | Tecnología |
|------|------------|
| Web | SvelteKit + Tailwind CSS |
| Backend / datos | Supabase (PostgreSQL, Auth, Storage, Realtime) |
| Móvil | Flutter (Android) |
| Mapas | Leaflet + OpenStreetMap |
| Correo | Brevo (API desde el servidor) |
| Hosting web | Vercel (CI/CD desde `main`) |

Sin cambios respecto al stack de referencia del documento, salvo Brevo como proveedor de correo (capa gratuita sin tarjeta).

## Estructura del monorepo

```
/web          Panel SvelteKit
/mobile       App Flutter Android
/supabase     schema.sql + seed.sql
PASO_A_PASO.md
BITACORA_IA.md
```

## Historias implementadas (MVP)

| ID | Historia | Estado |
|----|----------|--------|
| HU-01 | Despliegue web automático | Tras conectar Vercel |
| HU-02 | APK en GitHub Releases | Tras build release |
| HU-03 | Login y roles | Sí |
| HU-04 | Plantas + geocodificación + geocerca | Sí |
| HU-05 | Orden con clima | Sí |
| HU-06 | Tablero y detalle | Sí |
| HU-07 | Mis órdenes (app) | Sí |
| HU-08 | Check-in geocerca | Sí |
| HU-09 | Fotos y cierre | Sí |
| HU-10 | Reporte por correo | Sí (Brevo) |
| HU-11 | Tablero tiempo real | Sí (Supabase Realtime) |

## Variables de entorno

Copia `web/.env.example` → `web/.env` (local). En Vercel configura las mismas (nunca las subas a Git).

| Variable | Dónde | Pública? |
|----------|-------|----------|
| `SUPABASE_URL` | Web + build APK | Sí |
| `SUPABASE_ANON_KEY` | Web + build APK | Sí |
| `BREVO_API_KEY` | Solo Vercel / `.env` servidor | **NO** |
| `MAIL_FROM` | Solo servidor | Semipública |

App Android (solo públicas):

```bash
flutter build apk --release ^
  --dart-define=SUPABASE_URL=https://xxx.supabase.co ^
  --dart-define=SUPABASE_ANON_KEY=eyJ...
```

## Cómo correr en local

### 1. Supabase

1. Crea proyecto en [supabase.com](https://supabase.com) (free, sin tarjeta).
2. SQL Editor → pega y ejecuta `supabase/schema.sql`.
3. Authentication → Users → crea 1 coordinador + 2 técnicos.
4. Ajusta UUID en `supabase/seed.sql` y ejecútalo.
5. Authentication → Providers: Email habilitado.

### 2. Web

```bash
cd web
copy .env.example .env
# edita .env con URL y anon key
npm install
npm run dev
```

Abre http://localhost:5173

### 3. Móvil

```bash
cd mobile
flutter pub get
flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
```

## Despliegue

- **Panel web en producción:** https://campo-serv-five.vercel.app
- **Repositorio:** https://github.com/AdryBIS/CampoServ
- Cada push a `main` redepliega automáticamente en Vercel (HU-01).
- APK release se publica en **GitHub Releases** (HU-02).

## Usuarios de prueba

Se entregan **por separado** (no en este README): 1 Coordinador + 2 Técnicos.

## Licencia académica

Proyecto final — Programación Asistida con IA — FCA UACH.
