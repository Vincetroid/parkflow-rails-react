# 🔗 Módulo 07 — Integración full-stack: Rails API + React

Aquí es donde demuestras que puedes construir **features completas**, la habilidad que FLASH (y cualquier empresa de producto) contrata.

## 1. Arquitectura del repo

```
┌─────────────────────┐         ┌──────────────────────┐
│  React (Vite)       │  HTTP   │  Rails 7.2 API       │
│  localhost:5173     │ ──────► │  localhost:3000      │
│                     │  JSON   │                      │
│  App.jsx            │         │  routes → controllers│
│   ├─ Dashboard      │         │    → services        │
│   ├─ CheckInForm    │         │    → models          │
│   └─ SessionsTable  │         │        ↓             │
│  hooks/useApi.js    │         │     SQLite           │
│  api/client.js      │         └──────────────────────┘
└─────────────────────┘
```

Separación de responsabilidades:
- **`frontend/src/api/client.js`**: ÚNICO lugar que sabe de HTTP (URLs, headers, parseo de errores). Los componentes llaman `checkInVehicle(garageId, plate)`, no `fetch`. Cambiar de fetch a axios = tocar un archivo.
- **Rails**: controllers delgados → services (casos de uso) → modelos (reglas + persistencia).

## 2. El flujo completo de un check-in (nárralo en la entrevista)

1. Usuario escribe placa `ABC-123`, elige garage, submit.
2. React (`CheckInForm`) valida no-vacío, llama `checkInVehicle()` → `POST /api/v1/parking_sessions`.
3. Vite proxy reenvía a Rails (mismo origen para el navegador).
4. Router Rails → `Api::V1::ParkingSessionsController#create`.
5. Controller → `CheckInVehicle.call(...)` (service): busca o crea `Vehicle` (placa normalizada), valida capacidad y doble check-in, crea `ParkingSession` activa.
6. Respuesta `201` con JSON de la sesión / `422` con `{errors: [...]}`.
7. React: caso éxito → refresca sesiones y ocupación (callback `onSuccess` levantado a `App`); caso error → lo muestra junto al formulario.

Cada paso es una posible pregunta: ¿qué valida el front vs el back? (el front por UX, el back por **seguridad** — el front es evadible con curl).

## 3. Contrato de errores consistente

Backend siempre responde errores así:

```json
{ "errors": ["El garage está lleno"] }
```

Frontend los captura en un solo lugar ([client.js](../frontend/src/api/client.js)):

```js
async function request(path, options = {}) {
  const res = await fetch(path, { headers: { "Content-Type": "application/json" }, ...options })
  const body = res.status === 204 ? null : await res.json()
  if (!res.ok) throw new ApiError(body?.errors?.join(", ") || res.statusText, res.status)
  return body
}
```

Nota entrevista: `fetch` **no rechaza en 4xx/5xx** (solo en fallos de red) — hay que chequear `res.ok` a mano. Axios sí lanza. Esta diferencia es pregunta frecuente.

## 4. Optimistic vs pessimistic updates

Nuestro checkout es **pesimista**: espera el 200 y recién ahí refresca (correcto para dinero: el monto lo calcula el server). Un "like" sería **optimista**: actualizas UI ya, y reviertes si falla. Saber cuándo usar cada uno = criterio de producto.

## 5. Correr todo en desarrollo

```bash
# Terminal 1 — API
cd backend && bin/rails db:prepare db:seed && bin/rails s

# Terminal 2 — Frontend
cd frontend && npm install && npm run dev
# → abre http://localhost:5173
```

## 6. ¿Y en producción? (pregunta garantizada)

Opciones, de simple a compleja:
1. **Mismo host**: `npm run build` → copiar `dist/` a `backend/public/` → Rails sirve los estáticos. Un solo deploy.
2. **Separados**: front en CDN/Vercel, API en Fly/Render/Heroku + CORS con el dominio real. Escala independiente.
3. En Rails "clásico" mencionarías Hotwire/Turbo como alternativa sin SPA (saber que existe suma muchos puntos: es la apuesta actual de DHH/Rails 8).

Otros temas de producción para nombrar: variables de entorno (`VITE_API_URL`), Postgres en vez de SQLite, `RAILS_ENV=production`, precompilación, healthchecks.

## ✅ Checklist

- [ ] Narro el flujo check-in end-to-end sin mirar
- [ ] Explico validación front (UX) vs back (seguridad)
- [ ] Sé que fetch no lanza en 422 y cómo lo manejo
- [ ] Tengo un plan de deploy en 2 sabores

**Siguiente:** [Módulo 08 — Preguntas de entrevista](08-preguntas-entrevista.md)
