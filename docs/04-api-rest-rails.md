# 🔌 Módulo 04 — API REST en Rails (modo API)

Este backend se generó con `rails new backend --api`: sin views, sin cookies/sesiones por defecto, middleware reducido, `ApplicationController < ActionController::API`. FLASH expone su plataforma así: APIs que consumen apps, kioscos y partners (Waze, ParkMobile…).

## 1. Anatomía de un controller de API bien hecho

[app/controllers/api/v1/parking_sessions_controller.rb](../backend/app/controllers/api/v1/parking_sessions_controller.rb):

```ruby
module Api
  module V1
    class ParkingSessionsController < ApplicationController
      def create
        result = CheckInVehicle.call(
          garage: Garage.find(session_params[:garage_id]),
          license_plate: session_params[:license_plate],
          ev: session_params[:ev]
        )

        if result.success?
          render json: result.session.as_api_json, status: :created     # 201
        else
          render json: { errors: result.errors }, status: :unprocessable_entity  # 422
        end
      end

      private

      def session_params
        params.require(:parking_session).permit(:garage_id, :license_plate, :ev)   # strong params
      end
    end
  end
end
```

Puntos de entrevista:
- **Namespacing `Api::V1`** = versionado por URL. Alternativas: header `Accept` (más "puro", menos común). Di: "versiono desde el día 1 porque cambiar contratos con clientes móviles ya desplegados es carísimo".
- **Strong params**: whitelist explícita contra *mass assignment* (el ataque: `PATCH user[admin]=true`).
- **Status codes correctos**: son parte del contrato.

## 2. Status codes que debes usar bien

| Código | Símbolo Rails | Cuándo |
|--------|--------------|--------|
| 200 | `:ok` | GET/PATCH exitoso |
| 201 | `:created` | POST que creó recurso |
| 204 | `:no_content` | DELETE exitoso |
| 400 | `:bad_request` | Request malformado |
| 401 | `:unauthorized` | No autenticado |
| 403 | `:forbidden` | Autenticado pero sin permiso |
| 404 | `:not_found` | No existe |
| 409 | `:conflict` | Conflicto de estado (ej: checkout de sesión ya cerrada) |
| 422 | `:unprocessable_entity` | Validaciones fallaron (Rack 3 lo renombra a `:unprocessable_content` — dato para lucirte) |
| 500 | — | Bug tuyo (nunca lo devuelvas a propósito) |

## 3. Manejo de errores centralizado

En [application_controller.rb](../backend/app/controllers/application_controller.rb):

```ruby
class ApplicationController < ActionController::API
  rescue_from ActiveRecord::RecordNotFound do |e|
    render json: { errors: [e.message] }, status: :not_found
  end

  rescue_from ActionController::ParameterMissing do |e|
    render json: { errors: [e.message] }, status: :bad_request
  end
end
```

`rescue_from` evita repetir `begin/rescue` en cada action y garantiza **formato de error consistente** — los consumidores de tu API te lo agradecen.

## 4. Serialización: de objeto Ruby a JSON

Aquí usamos el enfoque más simple y sin dependencias — métodos `as_api_json` en el modelo:

```ruby
# ParkingSession
def as_api_json
  {
    id: id, status: status,
    license_plate: vehicle.license_plate,
    garage: { id: garage_id, name: garage.name },
    entered_at: entered_at, exited_at: exited_at,
    amount_cents: amount_cents
  }
end
```

En la entrevista menciona el espectro: `as_json` con `only/include` (rápido de escribir, se descontrola) → **Jbuilder** (vistas JSON, default Rails) → **serializers** (`active_model_serializers`, `blueprinter`, `jsonapi-serializer` — capa de presentación explícita). Elegimos método explícito por transparencia didáctica; en producción con más recursos usaría Blueprinter.

**Regla de oro: nunca `render json: @user` a secas** — expones columnas sensibles futuras (password_digest, tokens) sin darte cuenta.

## 5. CORS: el peaje del full-stack

React corre en `localhost:5173`, la API en `localhost:3000` → *cross-origin*. El navegador bloquea la respuesta salvo que la API lo permita. En [config/initializers/cors.rb](../backend/config/initializers/cors.rb):

```ruby
Rails.application.config.middleware.insert_before 0, Rack::Cors do
  allow do
    origins "http://localhost:5173"     # en prod: tu dominio exacto, nunca "*" con credenciales
    resource "/api/*", headers: :any, methods: [:get, :post, :patch, :delete, :options]
  end
end
```

Explicación entrevista-ready: "CORS es un mecanismo del **navegador**; el preflight `OPTIONS` pregunta a la API si el origen puede. No protege la API (curl lo ignora) — protege a los usuarios de sitios maliciosos usando sus credenciales."

## 6. Prueba la API con curl (hazlo de verdad)

```bash
# Garages con ocupación
curl http://localhost:3000/api/v1/garages

# Check-in
curl -X POST http://localhost:3000/api/v1/parking_sessions \
  -H "Content-Type: application/json" \
  -d '{"parking_session":{"garage_id":1,"license_plate":"NEW-001"}}'

# Checkout (calcula tarifa)
curl -X PATCH http://localhost:3000/api/v1/parking_sessions/1/checkout
```

## ✅ Checklist

- [ ] Explico strong params y el ataque que previenen
- [ ] Uso 201/404/409/422 correctamente y sé la diferencia 401 vs 403
- [ ] Sé qué es el preflight OPTIONS y qué problema resuelve CORS
- [ ] Tengo opinión sobre estrategias de serialización

**Siguiente:** [Módulo 05 — Testing con RSpec](05-testing-rspec.md)
