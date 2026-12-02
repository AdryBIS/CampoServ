# Bitácora de desarrollo con IA — CampoServ

**Estudiante:** (tu nombre)  
**Materia:** Programación Asistida con IA — FCA UACH  
**Herramientas de IA usadas:** Cursor (Composer / Auto)

## Decisiones clave

1. Stack de referencia respetado: SvelteKit + Tailwind + Supabase + Flutter.
2. Correo con Brevo (capa gratuita sin tarjeta) en lugar de Resend si este pedía tarjeta.
3. Mapas con Leaflet + mosaicos OpenStreetMap (E3); geocodificación Nominatim (E1); clima Open-Meteo (E2).
4. Seguridad con Row Level Security en PostgreSQL (el técnico solo ve sus órdenes).

## Prompts / sesiones importantes (resumen)

| # | Qué pedí a la IA | Resultado |
|---|------------------|-----------|
| 1 | Revisar el PDF de requerimientos y armar plan + proyecto | Guía PASO_A_PASO + monorepo web/mobile |
| 2 | Esquema SQL + RLS | `supabase/schema.sql` |
| 3 | Panel web: plantas, órdenes, realtime, correo | Rutas en `/web` |
| 4 | App Flutter: check-in y evidencias | `/mobile` |
| 5 | (completa tú) | |

## Errores difíciles y cómo se resolvieron

| Error | Cómo se resolvió |
|-------|------------------|
| (ejemplo) Marker de Leaflet no se veía | Configurar iconos / CSS de Leaflet |
| (completa con lo que te pase al probar) | |

## Qué puedo explicar en la defensa

- Flujo ASIGNADA → EN_SITIO → COMPLETADA  
- Por qué el check-in usa geocerca de 150 m  
- Dónde viven las políticas RLS  
- Por qué el correo se envía desde el servidor (`/api/reporte`) y no desde el navegador  
- Diferencia entre `anon key` (pública) y `service_role` (secreta; no la usamos en el APK)

## Tiempo aproximado

- Fase 0 cuentas:  
- Desarrollo asistido:  
- Pruebas y video:  
