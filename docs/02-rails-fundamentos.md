# 🛤️ Módulo 02 — Rails: fundamentos que preguntan siempre

## 1. La filosofía (suéltala en la entrevista)

- **Convention over Configuration**: la tabla `garages` ↔ modelo `Garage` ↔ controller `GaragesController`. No configuras, sigues la convención.
- **MVC**: Model (datos + reglas de negocio), View (en API mode: JSON), Controller (orquesta request → response).
- **DRY** y **fat model, skinny controller** (y cuando el modelo engorda demasiado → service objects, ver módulo 04).

## 2. El ciclo de vida de un request

```
Navegador/React
   → Router (config/routes.rb)          ¿qué controller#action atiende GET /api/v1/garages?
   → Middleware (CORS, sesiones, logs)
   → Controller (before_action, params)
   → Modelo (ActiveRecord → SQL)
   → Render (JSON)  → Response
```

Poder narrar este flujo de memoria es una pregunta de entrevista en sí misma.

## 3. Routing RESTful

Mira [backend/config/routes.rb](../backend/config/routes.rb):

```ruby
namespace :api do
  namespace :v1 do
    resources :garages, only: [:index, :show]
    resources :parking_sessions, only: [:index, :create] do
      member { patch :checkout }   # PATCH /api/v1/parking_sessions/:id/checkout
    end
  end
end
```

- `resources` genera las 7 rutas REST (index, show, new, create, edit, update, destroy).
- `only:` / `except:` para exponer solo lo necesario (buena práctica de API).
- `member` (actúa sobre UN recurso, lleva `:id`) vs `collection` (sobre el conjunto).
- `rails routes` en terminal = tu mapa.

## 4. Migraciones: la base de datos versionada

```ruby
class CreateParkingSessions < ActiveRecord::Migration[7.2]
  def change
    create_table :parking_sessions do |t|
      t.references :garage, null: false, foreign_key: true   # garage_id + índice + FK
      t.references :vehicle, null: false, foreign_key: true
      t.datetime :entered_at, null: false
      t.datetime :exited_at
      t.integer :status, default: 0, null: false             # enum respaldado por integer
      t.integer :amount_cents
      t.timestamps                                           # created_at / updated_at
    end
    add_index :parking_sessions, [:garage_id, :status]       # índice compuesto para queries frecuentes
  end
end
```

Puntos que suman:
- **Dinero en centavos (integer)**, nunca float (`0.1 + 0.2 != 0.3`).
- `null: false` y `foreign_key: true` en DB, no solo validaciones en el modelo: **la DB es la última línea de defensa** (race conditions se saltan las validaciones de Rails).
- Comandos: `rails db:migrate`, `rails db:rollback`, `rails db:seed`, `rails db:reset`.

## 5. ActiveRecord: asociaciones

Nuestro dominio ([código real](../backend/app/models)):

```ruby
class Garage < ApplicationRecord
  has_many :rates, dependent: :destroy
  has_many :parking_sessions, dependent: :destroy
  has_many :vehicles, through: :parking_sessions   # has_many :through para N-a-N con datos extra
end

class ParkingSession < ApplicationRecord
  belongs_to :garage      # belongs_to va donde vive la foreign key
  belongs_to :vehicle
end
```

- `dependent: :destroy` (ejecuta callbacks, lento) vs `dependent: :delete_all` (SQL directo, rápido) vs `:nullify`.
- `has_many :through` vs `has_and_belongs_to_many`: usa siempre `:through` — la tabla intermedia con modelo propio (aquí `ParkingSession`) casi siempre termina necesitando atributos (hora de entrada, monto…).

## 6. Validaciones vs constraints

```ruby
class Vehicle < ApplicationRecord
  validates :license_plate, presence: true, uniqueness: true
  normalizes :license_plate, with: ->(p) { p.strip.upcase }  # Rails 7.1+
end
```

Pregunta trampa: *"¿`validates :uniqueness` garantiza unicidad?"* → **No.** Dos requests simultáneos pasan la validación y ambos insertan. La garantía real es el **índice único en la DB** (`add_index :vehicles, :license_plate, unique: true`). Se usan **ambos**: la validación da errores amigables, el índice da la garantía.

## 7. Scopes y queries

```ruby
class ParkingSession < ApplicationRecord
  enum :status, { active: 0, completed: 1 }   # genera .active, .completed, #active?, etc.

  scope :recent_first, -> { order(entered_at: :desc) }
end

ParkingSession.active.recent_first.where(garage: garage)
```

- Los scopes son **encadenables** porque devuelven `ActiveRecord::Relation` (lazy: el SQL se ejecuta al iterar).
- `where(placa: x)` → SQL parametrizado. **Nunca** interpoles strings en `where("plate = '#{x}'")` → SQL injection.

## 8. El problema N+1 (LA pregunta de performance)

```ruby
# ❌ N+1: 1 query para sesiones + 1 query POR sesión para su vehículo
ParkingSession.active.each { |s| puts s.vehicle.license_plate }

# ✅ Eager loading: 2 queries en total
ParkingSession.active.includes(:vehicle).each { |s| puts s.vehicle.license_plate }
```

- `includes` (decide solo), `preload` (fuerza query separada), `eager_load` (fuerza LEFT JOIN).
- Detectarlo: gem `bullet`, o mirar los logs y ver la misma query repetida.
- En este repo: [parking_sessions_controller.rb](../backend/app/controllers/api/v1/parking_sessions_controller.rb) usa `includes(:vehicle, :garage)`.

## 9. Callbacks: úsalos con miedo

```ruby
before_save :normalizar_placa     # ✅ ok: afecta solo al propio registro
after_create :cobrar_tarjeta      # ❌ peligro: side effect externo escondido
```

Respuesta senior: callbacks para invariantes del propio modelo; **efectos secundarios** (emails, pagos, APIs externas) van en service objects llamados explícitamente. Los callbacks ocultos hacen los tests lentos y los bugs difíciles.

## ✅ Checklist

- [ ] Narro el ciclo request → response completo
- [ ] Sé qué genera `resources` y cuándo usar `member`/`collection`
- [ ] Explico por qué dinero va en centavos y unicidad va también en la DB
- [ ] Detecto y arreglo un N+1 con `includes`
- [ ] Tengo opinión formada sobre callbacks vs service objects

**Siguiente:** [Módulo 03 — El dominio parking](03-dominio-parking.md)
