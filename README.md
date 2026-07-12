# 🅿️ ParkFlow — Rails + React interview prep

Proyecto de estudio para **entrevistas técnicas de Ruby on Rails + React**, construido alrededor de un dominio real: la operación de estacionamientos, inspirado en la industria de [FlashParking](https://www.flashparking.com/) (plataforma de parking: sesiones ticketless, tarifas, ocupación en vivo, EV). *Proyecto educativo, no afiliado a FlashParking.*

**La idea:** en vez de estudiar Rails en abstracto, estudias una app pequeña pero *bien hecha* — con las decisiones de diseño explicadas y defendibles en entrevista — y la extiendes con ejercicios progresivos.

```
├── docs/        📚 La guía de estudio (en español) — EMPIEZA AQUÍ
├── backend/     Rails 7.2 API · SQLite · RSpec (31 specs)
└── frontend/    React 19 + Vite · dashboard de operaciones
```

## La guía de estudio

| # | Módulo | Qué cubre |
|---|--------|-----------|
| 00 | [Plan de estudio](docs/00-plan-de-estudio.md) | Ruta de 10 días + qué evalúan las entrevistas |
| 01 | [Ruby esencial](docs/01-ruby-esencial.md) | Bloques/procs/lambdas, Enumerable, mixins, idioms |
| 02 | [Rails fundamentos](docs/02-rails-fundamentos.md) | MVC, routing, migraciones, ActiveRecord, N+1 |
| 03 | [El dominio parking](docs/03-dominio-parking.md) | ERD, decisiones de modelado y cómo defenderlas |
| 04 | [API REST](docs/04-api-rest-rails.md) | Controllers, strong params, status codes, CORS, serialización |
| 05 | [Testing con RSpec](docs/05-testing-rspec.md) | Model/request/service specs, FactoryBot, control del tiempo |
| 06 | [React fundamentos](docs/06-react-fundamentos.md) | Hooks, fetch con loading/error/data, custom hooks |
| 07 | [Integración full-stack](docs/07-integracion-full-stack.md) | Proxy Vite, contrato de errores, flujo end-to-end, deploy |
| 08 | [Preguntas de entrevista](docs/08-preguntas-entrevista.md) | 18 preguntas con respuestas modelo + simulacro |
| 09 | [System design](docs/09-system-design-parking.md) | Parking a escala: edge-first, colas, idempotencia, multi-tenancy |
| 10 | [Ejercicios](docs/10-ejercicios.md) | 20 retos progresivos sobre este mismo repo |

## Correr el proyecto

Requisitos: Ruby ≥ 3.1, Node ≥ 20.

```bash
# Terminal 1 — API Rails (puerto 3000)
cd backend
bundle install
bin/rails db:prepare db:seed
bin/rails s

# Terminal 2 — Frontend React (puerto 5173)
cd frontend
npm install
npm run dev      # → http://localhost:5173
```

Tests del backend:

```bash
cd backend && bundle exec rspec        # 31 examples, 0 failures
```

Prueba rápida de la API:

```bash
curl http://localhost:3000/api/v1/garages
curl -X POST http://localhost:3000/api/v1/parking_sessions \
  -H "Content-Type: application/json" \
  -d '{"parking_session":{"garage_id":1,"license_plate":"ABC-123"}}'
```

## Qué demuestra el código

- **Backend**: API versionada (`Api::V1`), service objects (`FeeCalculator`, `CheckInVehicle`, `CheckOutVehicle`), validaciones de negocio (capacidad, doble check-in), enum como máquina de estados, normalización de placas, lock pesimista contra doble cobro (409), manejo de errores centralizado, dinero en centavos, índices con intención.
- **Tests**: 31 specs (modelos, servicio, requests) con FactoryBot, traits y tiempo congelado.
- **Frontend**: componentes con props/callbacks, custom hook `useApi` (loading/error/data), formulario controlado, estado levantado, cliente HTTP centralizado, medidores de ocupación accesibles.

## El dashboard

Cards de ocupación en vivo por garage (verde/ámbar/rojo según el porcentaje), formulario de check-in y tabla de sesiones activas con checkout que muestra el cobro calculado por el backend.

## Licencia

Código bajo licencia [MIT](LICENSE) — úsalo, cópialo y modifícalo libremente, sin garantías.

FlashParking® y las marcas mencionadas pertenecen a sus respectivos dueños; este es un proyecto educativo independiente que solo usa la industria del parking como caso de estudio, sin afiliación, respaldo ni uso de código o material de dicha empresa.
