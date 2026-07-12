# 🧪 Módulo 05 — Testing con RSpec: lo que separa juniors de seniors

En entrevistas Rails, testing no es opcional: te pedirán escribir un spec o justificar qué testearías. Este repo usa **RSpec + FactoryBot** (el stack de la industria; el default de Rails es Minitest — saber que existen ambos suma).

## 1. La pirámide en una app Rails API

```
        ▲  Request specs (spec/requests)  ← testean el stack HTTP completo: routing,
       ▲▲  controller, serialización, status codes. Tu mejor ROI en APIs.
      ▲▲▲  Service specs (spec/services)  ← lógica de negocio pura, rápidos.
     ▲▲▲▲  Model specs (spec/models)      ← validaciones, scopes, métodos.
```

(En una app con frontend propio añadirías system specs con Capybara.)

## 2. Model spec — [spec/models/parking_session_spec.rb](../backend/spec/models/parking_session_spec.rb)

```ruby
RSpec.describe ParkingSession, type: :model do
  describe "validaciones de negocio" do
    it "rechaza check-in si el garage está lleno" do
      garage = create(:garage, capacity: 1)
      create(:parking_session, garage: garage)               # ocupa el único lugar

      session = build(:parking_session, garage: garage)      # build NO guarda

      expect(session).not_to be_valid
      expect(session.errors[:base]).to include(/lleno/i)
    end
  end
end
```

Vocabulario que debes manejar:
- `describe` (unidad bajo test) / `context` ("cuando pasa X") / `it` (comportamiento esperado).
- **`build` vs `create`**: `build` instancia en memoria (rápido), `create` persiste. Usa `create` solo cuando la DB importa.
- `let` (lazy, memoizado) vs `let!` (se ejecuta ya) vs variables en `before`.

## 3. FactoryBot — [spec/factories](../backend/spec/factories)

```ruby
FactoryBot.define do
  factory :garage do
    sequence(:name) { |n| "Garage Centro #{n}" }
    capacity { 50 }

    trait :full do
      after(:create) do |garage|
        create_list(:parking_session, garage.capacity, garage: garage)
      end
    end
  end
end
```

- `sequence` evita colisiones de unicidad; `trait` empaqueta variantes (`create(:garage, :full)`).
- Factories vs fixtures: factories construyen **solo lo que el test necesita**, explícito y legible; fixtures son un dataset global compartido (rápido pero acoplado).
- Regla senior: **la factory mínima válida** — no metas asociaciones/datos extra "por si acaso": tests lentos y frágiles.

## 4. Request spec — [spec/requests/api/v1/parking_sessions_spec.rb](../backend/spec/requests/api/v1/parking_sessions_spec.rb)

```ruby
describe "PATCH /api/v1/parking_sessions/:id/checkout" do
  it "cierra la sesión y calcula el monto" do
    session = create(:parking_session, entered_at: 2.hours.ago)

    patch "/api/v1/parking_sessions/#{session.id}/checkout"

    expect(response).to have_http_status(:ok)
    body = response.parsed_body
    expect(body["status"]).to eq("completed")
    expect(body["amount_cents"]).to eq(600)   # 2h * $3.00
  end

  it "responde 409 si la sesión ya estaba cerrada" do
    session = create(:parking_session, :completed)

    patch "/api/v1/parking_sessions/#{session.id}/checkout"

    expect(response).to have_http_status(:conflict)
  end
end
```

Fíjate en el patrón **Arrange / Act / Assert** (una línea en blanco entre cada fase). Los entrevistadores lo leen al instante.

## 5. Controlar el tiempo (clave en un dominio de tarifas por hora)

```ruby
it "cobra 1 hora mínima aunque salga a los 10 minutos" do
  travel_to Time.zone.local(2026, 7, 1, 10, 0) do
    session = create(:parking_session, entered_at: Time.current)
    travel 10.minutes
    expect(FeeCalculator.new(session:, exit_time: Time.current).call).to eq(300)
  end
end
```

`travel_to` / `travel` (ActiveSupport::Testing::TimeHelpers) congela el reloj: tests deterministas. Mencionar esto en una entrevista de dominio "por horas" es un golazo.

## 6. Qué testear (la pregunta meta)

✅ Testea: reglas de negocio (capacidad, doble check-in), cálculos (tarifas, topes), contratos HTTP (status + shape del JSON), casos borde (0 minutos, cruce de medianoche).
❌ No testees: el framework (`belongs_to` funciona), getters triviales, detalles internos que cambiarían con un refactor legítimo.

> Frase para la entrevista: "Testeo comportamiento observable, no implementación: si refactorizo sin cambiar comportamiento, mis tests no deberían romperse."

## 7. Correr los tests

```bash
cd backend
bundle exec rspec                                  # toda la suite
bundle exec rspec spec/services -f doc             # con descripción legible
bundle exec rspec spec/models/garage_spec.rb:12    # un solo ejemplo
```

## ✅ Checklist

- [ ] Distingo model/request/service specs y qué cubre cada uno
- [ ] Explico build vs create, let vs let!
- [ ] Escribo un request spec de memoria con Arrange/Act/Assert
- [ ] Sé congelar el tiempo y por qué
- [ ] Articulo QUÉ testear y qué no

**Siguiente:** [Módulo 06 — React fundamentos](06-react-fundamentos.md)
