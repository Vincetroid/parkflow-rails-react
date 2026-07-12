# 🅿️ Módulo 03 — Modelando el dominio: un FlashParking en miniatura

FlashParking opera **17,000+ ubicaciones** y procesa **1.5B+ transacciones**: su core es convertir un activo físico (un garage) en una operación digital de ingresos. ParkFlow modela ese core mínimo viable. En la entrevista, saber *traducir un negocio a modelos* vale más que memorizar sintaxis.

## El ERD

```
┌────────────┐ 1     N ┌──────────────────┐ N     1 ┌────────────┐
│   Garage   │─────────│  ParkingSession  │─────────│  Vehicle   │
│────────────│         │──────────────────│         │────────────│
│ name       │         │ garage_id (FK)   │         │ license_   │
│ address    │         │ vehicle_id (FK)  │         │   plate ✱  │
│ capacity   │         │ entered_at       │         │ ev (bool)  │
│ ev_spots   │         │ exited_at        │         └────────────┘
└────────────┘         │ status (enum)    │
      │ 1              │ amount_cents     │         ✱ único (índice)
      │                └──────────────────┘
      │ N
┌────────────┐
│    Rate    │
│────────────│
│ name       │
│ hourly_cents
│ daily_max_cents
│ active     │
└────────────┘
```

## Decisiones de diseño (y cómo defenderlas)

### 1. `ParkingSession` es el corazón — y es una *join table con vida propia*

Un vehículo usa muchos garages; un garage recibe muchos vehículos → relación N-a-N. Pero la relación **tiene datos propios** (cuándo entró, cuándo salió, cuánto pagó) → `has_many :through` con modelo explícito, jamás `has_and_belongs_to_many`.

> Analogía FLASH: es la "transacción" de las 1.5B — el evento facturable.

### 2. El estado es un `enum` con máquina de estados implícita

```ruby
enum :status, { active: 0, completed: 1 }
```

`active` → (checkout) → `completed`. Una sesión no puede completarse dos veces (el service object lo valida). Si crece (reservada, cancelada, en_disputa…), mencionarías `aasm` o `state_machines` — pero para 2 estados, un enum es la respuesta correcta: **no sobre-ingenierías**.

### 3. La ocupación se **calcula**, no se almacena

```ruby
def occupancy = parking_sessions.active.count
```

¿Por qué no una columna `occupied_spots` que se incrementa/decrementa? Porque un contador mantenido a mano se **desincroniza** (bugs, race conditions, jobs fallidos). Derivar del dato fuente es siempre consistente. *Trade-off*: a escala FLASH (miles de lecturas/seg) cachearías con `counter_cache` o Redis — di ambas cosas y ganas la pregunta.

### 4. Una regla de negocio real: no entrar si está lleno, ni dos veces

```ruby
# ParkingSession
validate :garage_has_capacity, on: :create
validate :vehicle_not_already_parked, on: :create
```

Reglas que cruzan varios registros viven en **validaciones custom** (o en el service/DB si hay concurrencia seria — ver módulo 09).

### 5. El dinero: centavos + cálculo en un service object

`FeeCalculator` ([código](../backend/app/services/fee_calculator.rb)) implementa la política de precios:

- Se cobra por **hora o fracción** (`ceil`): 61 minutos = 2 horas.
- **Tope diario** (`daily_max_cents`): como en garages reales, capea el importe por cada día.
- Mínimo 1 hora.

¿Por qué un service object y no un método del modelo? La tarifa depende de sesión + rate + reloj; es lógica de negocio con matices que quieres testear aislada y que mañana crece (descuentos, validaciones de comercios, precios por demanda — FLASH hace *yield management*). El modelo guarda estado; el servicio ejecuta el caso de uso.

## Practica el diálogo de entrevista

**P: "Diseña el modelo de datos para un sistema de parking."**
Respuesta guiada: (1) identifica actores → garage, vehículo; (2) identifica el *evento* de negocio → la sesión; (3) precio como entidad aparte (cambia con el tiempo, varias tarifas por garage); (4) menciona índices: `[garage_id, status]` para ocupación, único en `license_plate`.

**P: "¿Dónde pondrías el cálculo del cobro?"**
Service object + explica el porqué (testeable, crece, sin side effects escondidos).

**P: "¿Cómo evitas que dos autos tomen el último lugar?"**
Validación como primera capa + reconoce el race condition + soluciones DB: lock pesimista (`garage.lock!` dentro de transacción) o constraint/contador atómico. (Profundiza en el [módulo 09](09-system-design-parking.md).)

## ✅ Checklist

- [ ] Dibujo el ERD de memoria en < 3 minutos
- [ ] Justifico `has_many :through` vs HABTM con este ejemplo
- [ ] Explico por qué ocupación se deriva y cuándo la cachearía
- [ ] Defiendo el service object para el cobro

**Siguiente:** [Módulo 04 — API REST en Rails](04-api-rest-rails.md)
