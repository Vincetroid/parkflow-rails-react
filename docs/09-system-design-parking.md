# 🏗️ Módulo 09 — System design: parking a escala FlashParking

Pregunta tipo: **"Diseña la plataforma de parking de FLASH: 17,000 ubicaciones, 1.5B transacciones, hardware en los garages (cámaras LPR, barreras), apps de pago y partners externos."** 45 minutos. Aquí el guion.

## 1. Aclara requisitos (5 min — hazlo SIEMPRE)

Funcionales: entrada/salida sin ticket (cámara lee placa), cobro automático, ocupación en tiempo real, tarifas por ubicación/horario, integración con partners (Waze/ParkWhiz venden reservas), dashboard del operador.

No funcionales: **la barrera debe abrir aunque la nube esté caída** (disponibilidad > consistencia en el edge), cobros exactamente-una-vez, ocupación con staleness aceptable (~segundos), picos de eventos (estadio: 5,000 salidas en 30 min).

Números rápidos: 1.5B tx/año ≈ 47 tx/seg promedio → picos locales de 100-500x en eventos. El promedio engaña: **diseña para el pico local**.

## 2. Arquitectura de alto nivel

```
[Cámara LPR / Barrera / Kiosco]        (por garage)
        │ eventos entrada/salida
        ▼
[Gateway local (edge)] ──── cache de listas (permitidos, tarifas) para operar OFFLINE
        │ cola local si no hay red (store-and-forward)
        ▼  HTTPS / MQTT
[API de ingesta de eventos]  →  [Cola: Kafka/SQS]  →  [Workers]
                                        │                ├─ SessionService (abre/cierra sesiones)
                                        │                ├─ PricingService (calcula tarifa)
                                        │                └─ BillingService (cobra, idempotente)
[API pública REST]  ←  Postgres (particionado por tenant/región) + Redis (ocupación caliente)
        │
        ├─ App conductor / Dashboard operador (React)
        └─ Webhooks a partners + API B2B
```

## 3. Decisiones clave y sus porqués (el corazón de la entrevista)

### Edge-first: el garage funciona sin internet
La barrera consulta al gateway **local** (lista de placas con sesión/reserva, tarifas cacheadas). Los eventos se encolan localmente y se sincronizan al volver la red (*store-and-forward*). Trade-off: la nube ve el estado con retraso → **consistencia eventual** aceptada a cambio de disponibilidad física. Esta es LA respuesta diferenciadora en dominios con hardware.

### Eventos, no CRUD, entre garage y nube
`{type: "vehicle_entered", plate: "ABC123", garage_id, occurred_at, event_id}`. Una cola (Kafka/SQS) absorbe los picos del estadio, desacopla productores/consumidores y permite reprocesar. Los eventos pueden llegar **duplicados o fuera de orden** → consumidores idempotentes (dedupe por `event_id`) y lógica tolerante (salida antes que entrada: guarda y reconcilia).

### Cobro exactamente-una-vez (bueno: al-menos-una-vez + idempotencia)
"Exactly-once" no existe end-to-end; se simula: reintentos (at-least-once) + `Idempotency-Key` en BillingService + unique constraint en DB sobre `(session_id)` del cargo. El retry del worker no duplica el cobro porque la segunda inserción viola el índice y se descarta con gracia.

### Ocupación en tiempo real
Contador en Redis por garage (`INCR/DECR` al procesar eventos) para lecturas masivas (apps, Waze), reconciliado periódicamente contra la verdad (sesiones activas en Postgres) porque los contadores derivan. Push al dashboard vía WebSockets/ActionCable o polling de 10s (di que para un dashboard de operador, polling corto es más simple y suficiente).

### El último lugar libre (race condition clásica)
En una sola DB: `SELECT ... FOR UPDATE` sobre el garage (lock pesimista) o `UPDATE garages SET occupied = occupied + 1 WHERE id = ? AND occupied < capacity` (atómico, chequea filas afectadas). Distribuido/edge: **overbooking controlado** — los garages reales aceptan ~5% de sobreventa; a veces la respuesta correcta es de negocio, no técnica. Decir eso te distingue.

### Multi-tenancy (17,000 ubicaciones, miles de operadores)
`tenant_id` en cada tabla + scoping automático (gem `acts_as_tenant`) como base; particionado de Postgres por tenant/región al crecer. Row-level security como refuerzo. Evita "una DB por tenant" salvo enterprise con requisitos legales: operacionalmente carísimo.

### Webhooks a partners
Firmados (HMAC), con reintentos exponenciales y endpoint de re-sincronización (el partner que estuvo caído pide "todo desde T"). Nunca asumas que el webhook llegó.

## 4. Stack concreto si te preguntan "¿con qué lo construyes?"

Rails (API + dashboard) — productividad y ecosistema maduro; Postgres particionado; Redis (cache + colas ligeras); Kafka o SQS para ingesta; Sidekiq/Solid Queue para jobs; Go/Rust solo si el gateway edge necesita footprint mínimo. **Defiende Rails**: "el 95% de este sistema es CRUD + reglas de negocio + integraciones; Rails lo hace con un equipo chico. Los hot paths se optimizan puntualmente."

## 5. Cómo repartir los 45 minutos

| Min | Fase |
|-----|------|
| 0-5 | Requisitos + números |
| 5-15 | Diagrama de cajas de alto nivel |
| 15-30 | Profundiza donde el entrevistador muerda (cobro, edge, ocupación) |
| 30-40 | Modelo de datos + un flujo end-to-end (entrada → salida → cobro) |
| 40-45 | Bottlenecks, monitoreo, "¿qué harías con más tiempo?" |

Regla: **habla de trade-offs, no de soluciones únicas.** "X me da A pero me cuesta B; con los requisitos que dijiste, elijo X."

**Siguiente:** [Módulo 10 — Ejercicios progresivos](10-ejercicios.md)
