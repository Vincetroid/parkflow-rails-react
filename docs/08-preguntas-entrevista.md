# 🎯 Módulo 08 — Preguntas de entrevista con respuestas modelo

Practica respondiendo **en voz alta, en menos de 90 segundos** cada una. Las respuestas modelo son el *esqueleto*: hazlas tuyas.

## Ruby

**1. ¿Qué diferencia hay entre `nil?`, `empty?`, `blank?` y `present?`?**
`nil?` es Ruby puro (¿es nil?). `empty?` es de colecciones/strings (¿tamaño 0? — explota en nil). `blank?` y `present?` son de Rails/ActiveSupport: `blank?` = nil, false, "", "  ", [], {} — y `present?` es su negación. En una API: `params[:plate].blank?` cubre nil y string vacío de un golpe.

**2. ¿Duck typing?**
"Si camina como pato…": importa qué métodos responde el objeto, no su clase. `FeeCalculator` acepta cualquier objeto con `entered_at` — una sesión real o un double de test. Es la base de por qué los mocks son tan naturales en Ruby.

**3. ¿`==`, `equal?`, `eql?`?**
`==` igualdad de valor (redefinible), `equal?` identidad de objeto (mismo object_id, no se redefine), `eql?` valor + tipo (`1 == 1.0` es true, `1.eql?(1.0)` es false).

**4. ¿Qué es un módulo y en qué se diferencia de una clase?**
Módulo = contenedor de métodos/constantes; no se instancia ni hereda. Usos: mixins (`include`/`extend`) y namespacing (`Api::V1`). Clase = módulo + instanciación + herencia (una sola superclase; los mixins son la alternativa a herencia múltiple).

## Rails / ActiveRecord

**5. ¿Qué hace `belongs_to` exactamente en Rails moderno?**
Define el lado que tiene la FK, agrega métodos (`session.garage`, `build_garage`…) y desde Rails 5 **valida presencia por defecto** (`optional: true` para desactivar). En DB debe respaldarse con `null: false` + foreign key real.

**6. `find` vs `find_by` vs `where`.**
`find(id)` → registro o **excepción** `RecordNotFound` (perfecto para APIs: se mapea a 404 con `rescue_from`). `find_by(...)` → registro o **nil** (tú decides el manejo). `where` → **Relation** lazy, encadenable, nunca explota.

**7. ¿Qué es un N+1 y cómo lo resuelves? Da un ejemplo de este proyecto.**
En `/api/v1/parking_sessions` serializamos la placa de cada sesión: sin nada, 1 query de sesiones + N de vehículos. Con `includes(:vehicle, :garage)` Rails precarga en 2-3 queries. Detección: logs, gem bullet, o `strict_loading!` (Rails 6.1+) que explota si hay lazy loading.

**8. ¿Transacciones en Rails?**
`ActiveRecord::Base.transaction do ... end` — todo o nada; rollback si algo lanza excepción. En ParkFlow, el checkout (cerrar sesión + calcular monto) va en transacción; si mañana insertamos un `Payment`, ambos escriben o ninguno. Ojo: `save` devuelve false y NO revierte — dentro de transacciones usa los métodos bang (`save!`, `update!`).

**9. ¿Cómo protege Rails contra SQL injection y mass assignment?**
SQL injection: queries parametrizadas (`where(plate: x)` o `where("plate = ?", x)`) — nunca interpolar. Mass assignment: strong params (`params.require(:x).permit(...)`) — solo campos whitelisted llegan al modelo.

**10. ¿Qué gema/stack usarías para background jobs y para qué casos?**
ActiveJob como interfaz + Sidekiq (Redis) como backend clásico; en Rails 8, Solid Queue (DB-backed) es el default. Casos en parking: enviar recibo por email, notificar webhook al operador, recalcular reportes nocturnos — todo lo que no debe bloquear el request.

**11. ¿Caching en Rails?**
Fragment caching (vistas), caching de bajo nivel `Rails.cache.fetch("garage/#{id}/occupancy", expires_in: 10.seconds) { ... }`, HTTP caching (`stale?`/ETags). Clave: invalidación — por eso el TTL corto para ocupación es pragmático.

**12. ¿Puma? ¿Por qué importa el pool de DB?**
Puma es el server multihilo default. Cada thread puede necesitar una conexión: `pool` en database.yml debe ≥ threads de Puma, o verás `ConnectionTimeoutError` bajo carga.

## API / HTTP

**13. ¿REST? ¿Qué hace RESTful a una API?**
Recursos (sustantivos) + verbos HTTP con semántica (GET seguro/idempotente, PUT/PATCH/DELETE idempotentes, POST no) + status codes correctos + sin estado en el servidor (cada request se autoexplica). `PATCH /parking_sessions/:id/checkout` es una acción de dominio aceptable — o modelarías `POST /checkouts` como recurso si quieres purismo.

**14. ¿Cómo autenticarías esta API?**
Para el dashboard interno: JWT corto + refresh token, o mejor aún sesiones con cookie `HttpOnly; SameSite` si front y API comparten dominio (inmune a XSS-robo de token). Para partners máquina-a-máquina (estilo FLASH ↔ ParkWhiz): API keys por cliente con scopes y rate limiting (`rack-attack`). Decir los dos contextos = senior.

**15. ¿Idempotencia? ¿Por qué le importa a un sistema de pagos/parking?**
Repetir la operación produce el mismo resultado. El retry de un `POST /payments` no debe cobrar dos veces → `Idempotency-Key` en el header, se guarda la respuesta de la primera ejecución. Nuestro checkout responde 409 si la sesión ya está cerrada: misma familia de problema.

## React

**16. ¿Virtual DOM?**
Representación en memoria del UI; en cada render React la recalcula, hace *diffing* contra la anterior y aplica al DOM real solo el mínimo de mutaciones. Por eso el estado inmutable importa: comparar referencias es barato.

**17. ¿`useEffect` con `[]`, sin array, y con deps?**
Sin array: cada render. `[]`: solo al montar (fetch inicial). `[x]`: al montar y cuando `x` cambie. Cleanup en el `return`. Bonus: en StrictMode dev, el efecto corre doble para detectar cleanup mal hecho.

**18. ¿Cómo evitas renders innecesarios?**
Primero medir (React DevTools Profiler). Luego: `memo` para componentes puros con props estables, `useMemo`/`useCallback` para referencias estables, levantar/bajar estado a donde corresponde. Y decir: "la mayoría de las apps no lo necesitan; optimización prematura es el enemigo".

## Comportamiento (no las descuides)

- "Cuéntame de un bug difícil" → usa el método STAR, elige uno con **datos** (race condition, N+1 en producción).
- "¿Por qué te interesa [la empresa]?" → si es tipo FLASH: infraestructura física + software, transacciones reales, escala. Sé específico.
- Ten 2-3 preguntas para ellos: "¿cómo es su pipeline de deploy?", "¿monolito o servicios?", "¿cómo testean?".

## Simulacro final (60 min, cronómetro)

1. (10') Explica la arquitectura de ParkFlow con el ERD.
2. (20') Live coding: agrega `DELETE /api/v1/parking_sessions/:id` (cancelar sesión activa) con spec.
3. (20') Diseña: "¿cómo agregarías reservas de lugares?" (modelo, endpoints, conflictos).
4. (10') Preguntas mías → respóndelas con el [módulo 09](09-system-design-parking.md).
