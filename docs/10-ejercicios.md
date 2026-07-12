# 🏋️ Módulo 10 — Ejercicios progresivos

Cada ejercicio se hace **sobre este repo**. Regla: primero el spec (o al menos el spec inmediatamente después), y cada feature en una rama con nombre decente (`feature/cancel-session`). Así practicas el flujo real de trabajo, no solo sintaxis.

## Nivel 1 — Calentamiento (consola y modelos)

1. **Explora en `rails c`**: encuentra todos los vehículos EV estacionados ahora mismo, el garage con más ocupación, y la recaudación total de hoy. Sin mirar los modelos, solo con lo que sabes de AR.
   *Practica: query interface, asociaciones.*
2. **Scope nuevo**: agrega `ParkingSession.long_stays` (sesiones activas de más de 24h) + spec. Úsalo en la consola.
3. **Validación**: las placas deben tener entre 5 y 10 caracteres. Agrega la validación + spec (¿qué pasa con las placas ya sembradas?).

## Nivel 2 — API (el pan de cada día)

4. **Cancelar sesión**: `DELETE /api/v1/parking_sessions/:id` — solo si está activa y tiene menos de 5 minutos (gracia de arrepentimiento). Si no, 422/409. Request spec incluido. *La entrevista clásica de "agrega un endpoint".*
5. **Recaudación**: `GET /api/v1/garages/:id/revenue?date=2026-07-12` → `{date, total_cents, sessions_count}`. Cuidado con zonas horarias (`Time.zone`).
6. **Paginación**: agrega `page`/`per_page` al index de sesiones (sin gems primero; luego mira `pagy`). Devuelve metadatos en headers o en el body — justifica tu elección.
7. **Búsqueda**: `GET /api/v1/parking_sessions?plate=ABC` (parcial, insensible a mayúsculas). ¿Por qué `where("license_plate LIKE ?", "%#{q}%")` con interpolación directa sería un bug grave?

## Nivel 3 — Dominio más rico

8. **Payment**: modelo `Payment (parking_session, amount_cents, status, idempotency_key)` + `POST /api/v1/parking_sessions/:id/payments`. El checkout ya no cobra: genera un payment pendiente. Unique index sobre `idempotency_key`. *Practica: idempotencia real.*
9. **Reservation**: reservas con `starts_at/ends_at`. Regla dura: la suma de sesiones activas + reservas vigentes no puede superar `capacity`. ¿Dónde vive esa regla? ¿Qué pasa con dos reservas simultáneas? (`with_lock`).
10. **Tarifa EV**: los vehículos EV pagan +20% (cargan batería). Modifica `FeeCalculator` con TDD estricto: spec rojo primero.
11. **Auth con JWT**: gem `jwt`, `POST /api/v1/login` (usuario hardcodeado está bien), `before_action :authenticate!` en los endpoints de escritura. Bonus: explica por qué guardar el JWT en localStorage es discutible.

## Nivel 4 — Full-stack

12. **Widget de recaudación**: consume tu endpoint del ej. 5 y muestra la recaudación del día por garage en el dashboard.
13. **Auto-refresh**: la ocupación se actualiza sola cada 10 segundos (`setInterval` dentro de `useEffect` — el cleanup es la parte evaluable).
14. **Búsqueda con debounce**: input que filtra sesiones por placa llamando a tu endpoint del ej. 7, con debounce de 300ms sin librerías.
15. **Historial**: nueva vista/tab "Completadas" con las últimas 20 sesiones cobradas y su monto.

## Nivel 5 — El estirón (diferenciadores)

16. **Simulador LPR**: script Ruby (`bin/simulate_traffic`) que cada pocos segundos hace check-in/checkout aleatorio vía HTTP, como si fueran cámaras. Deja el dashboard abierto y míralo vivir.
17. **Job + recibo**: al completar checkout, un `ReceiptJob` (ActiveJob, adapter async) escribe un "recibo" en logs/archivo. Discute: ¿por qué NO en un `after_save`?
18. **Webhook saliente**: al cerrar una sesión, POST firmado (HMAC-SHA256) a una URL configurable, con 3 reintentos exponenciales. Verifica la firma en un endpoint receptor de juguete.
19. **Rate limiting**: `rack-attack`, máximo 60 requests/min por IP en la API pública. Spec incluido.
20. **Postgres**: migra el proyecto de SQLite a Postgres localmente (database.yml, `psql`). Documenta cada paso que te sorprendió — eso que te sorprendió es justo lo que preguntan.

---

### Cómo saber si estás listo

Puedes hacer el ejercicio 4 (endpoint nuevo con spec) en **menos de 30 minutos** hablando en voz alta mientras lo haces. Ese es exactamente el formato de la mayoría de los live codings Rails.
