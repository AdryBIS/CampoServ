# CampoServ — Guía paso a paso (sin saber programar)

**Entrega:** viernes 4 de diciembre de 2026  
**Meta:** sistema en producción (web pública + APK en el celular) que cumpla el escenario 10.2 del documento.

Tú creas las **cuentas** y me pasas las **llaves**. Yo (la IA en Cursor) escribo el código, la base de datos y te guío en cada clic.

---

## Qué es este proyecto (en 30 segundos)

SINSA necesita:

1. **Panel web** (para Laura, la coordinadora): plantas, órdenes, clima, tablero en vivo, enviar reporte por correo.
2. **App Android** (para Miguel, el técnico): ver órdenes, check-in cerca de la planta, fotos y cerrar.
3. **Todo gratis**, sin tarjeta de crédito.

---

## FASE 0 — Cuentas que TÚ debes crear (hoy, ~45 min)

Hazlas en este orden. Anota usuario/contraseña en un bloc de notas **fuera** del proyecto (nunca en GitHub).

### 0.1 GitHub (obligatorio)

1. Entra a https://github.com y crea una cuenta (o inicia sesión).
2. Cuando te diga, crearemos el repositorio `CampoServ` (público o privado).
3. Necesitamos GitHub para: código, historial de commits, Releases (APK) y despliegue automático.

### 0.2 Supabase (obligatorio — base de datos + login + fotos)

1. Entra a https://supabase.com → **Start your project** (capa gratuita, **sin tarjeta**).
2. Crea una organización y un proyecto llamado `camposerv`.
3. Elige región cercana (por ejemplo East US o South America).
4. Cuando el proyecto esté listo, ve a **Project Settings → API** y copia:
   - **Project URL**
   - **anon public** key
   - **service_role** key (secreta: solo para servidor, nunca en la app)
5. Pásame la URL y la anon key por el chat (la service_role solo la pondremos en Vercel, no en el código).

### 0.3 Vercel (obligatorio — hosting web gratis)

1. Entra a https://vercel.com con tu cuenta de **GitHub**.
2. No conectes el proyecto todavía; lo haremos cuando el código esté listo.
3. Confirma que el plan Free no pide tarjeta (si pide, usa Netlify: https://netlify.com).

### 0.4 Brevo o Resend (obligatorio — correo del reporte)

**Opción A — Brevo (recomendada si Resend pide tarjeta):**
1. https://www.brevo.com → crear cuenta gratuita.
2. Verifica tu correo.
3. Ve a SMTP & API → API Keys → crea una clave.
4. Guárdala; la usaremos solo en el servidor (Vercel).

**Opción B — Resend:**
1. https://resend.com → Free.
2. Si pide tarjeta de crédito, **no la uses** (resta puntos). Usa Brevo.

### 0.5 Contarme en el chat

Cuando termines Fase 0, escribe aquí:

```
Listo Fase 0
- GitHub usuario: …
- Supabase URL: …
- Supabase anon key: …
- Correo: Brevo o Resend (y que ya tienes la API key)
- Vercel: cuenta creada con GitHub
```

**No pegues la service_role ni la API key del correo en el README ni en commits.**

---

## FASE 1 — Base del proyecto (yo lo hago; tú solo apruebas)

Yo creo:

- Carpetas `/web` (panel) y `/mobile` (app Android)
- Tablas en Supabase: perfiles, plantas, órdenes, evidencias
- Seguridad (RLS): el técnico solo ve sus órdenes
- Login compartido web + app

**Tú:** cuando te diga, en Supabase SQL Editor pegas un archivo `.sql` que te daré y das clic en Run.

---

## FASE 2 — Panel web (coordinadora)

Historias: HU-03, HU-04, HU-05, HU-06, HU-10, HU-11 (+ APIs E1, E2, E3)

Pantallas:

1. Inicio de sesión  
2. Plantas (Ubicar con mapa + geocerca 150 m)  
3. Crear orden (con clima)  
4. Tablero en tiempo real  
5. Detalle + Enviar reporte al cliente  

**Tú:** pruebas en el navegador cuando te diga “abre localhost”.

---

## FASE 3 — App Android (técnico)

Historias: HU-07, HU-08, HU-09 (+ HU-02)

Pantallas:

1. Login  
2. Mis órdenes (deslizar para actualizar)  
3. Check-in (solo a ≤ 150 m)  
4. Fotos Antes/Después + notas + cerrar  

**Tú:** necesitas un celular Android (o emulador). Instalarás el APK al final.

---

## FASE 4 — Producción (obligatorio para no bajar a 60)

- Push a `main` → Vercel despliega la web (HU-01)
- APK en GitHub Releases apuntando a producción (HU-02)
- Variables de entorno en Vercel (no en el repo)

---

## FASE 5 — Entregables de la rúbrica

| # | Entregable | Quién |
|---|------------|-------|
| 1 | Repo GitHub | juntos |
| 2 | URL pública web | Vercel |
| 3 | APK en Releases | juntos |
| 4 | README | yo |
| 5 | Usuarios de prueba (1 coordinador + 2 técnicos) | juntos en Supabase Auth |
| 6 | 5 plantas Chihuahua + 8 órdenes | yo (SQL semilla) |
| 7 | Video demo ≤ 5 min (escenario 10.2) | **TÚ** con celular + laptop |
| 8 | Bitácora de desarrollo con IA | yo te dejo plantilla; **TÚ** completas |

---

## Rúbrica — a qué apuntamos (100 pts)

| Criterio | Pts | Historias |
|----------|-----|-----------|
| Plataforma y acceso | 10 | HU-01, 02, 03 |
| Plantas y geocerca | 8 | HU-04 |
| Órdenes panel web | 15 | HU-05, 06, 11 |
| App del técnico | 20 | HU-07, 08, 09 |
| Reporte correo | 5 | HU-10 |
| APIs externas | 10 | E1, E2, E3 |
| Seguridad | 10 | RLS + cero secretos |
| Entregables | 10 | README, commits, semilla, video |
| Defensa + bitácora | 12 | explicar código + bitácora |

**Reglas duras:** sin web/APK en producción → máx 60. Sin flujo punta a punta → máx 80. Secretos en repo → −10.

Extras opcionales (máx +10): feriado, cancelar, cómo llegar, firma, mapa, dashboard… (después del MVP).

---

## Orden de trabajo día a día (sugerido)

| Día | Enfoque |
|-----|---------|
| Hoy (1 dic) | Fase 0 cuentas + Fase 1 BD + arranque web |
| 2 dic | Completar web (plantas, órdenes, realtime, correo) |
| 3 dic | App Android + APK + datos semilla |
| 4 dic | Despliegue, prueba escenario 10.2, video, bitácora, entrega |

---

## Qué hacer AHORA (solo esto)

1. Crea las 4 cuentas de la Fase 0.  
2. Responde en el chat con el bloque “Listo Fase 0”.  
3. Mientras tanto, yo sigo creando el código en esta carpeta.

Si te atoras en algún clic de Supabase/Vercel/Brevo, manda captura y te digo exactamente dónde dar clic.
