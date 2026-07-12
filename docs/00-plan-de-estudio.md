# 📋 Plan de estudio — Rails + React para entrevista técnica

> Proyecto: **ParkFlow**, una plataforma de gestión de estacionamientos inspirada en el negocio de [FlashParking](https://www.flashparking.com/) (software de parking: control de acceso, sesiones sin ticket, tarifas, pagos, ocupación en tiempo real, EV charging).

## Cómo usar este repo

1. **Lee el módulo del día** en `docs/`.
2. **Estudia el código real** del repo que implementa ese concepto (cada módulo enlaza archivos).
3. **Haz los ejercicios** de `docs/10-ejercicios.md` asociados al módulo.
4. **Practica en voz alta**: explica cada decisión como si estuvieras en la entrevista.

## Ruta de 10 días

| Día | Módulo | Tema | Práctica |
|-----|--------|------|----------|
| 1 | [01](01-ruby-esencial.md) | Ruby esencial: bloques, símbolos, mixins | Ejercicios Ruby puro |
| 2 | [02](02-rails-fundamentos.md) | Rails: MVC, routing, migraciones | Leer `config/routes.rb`, correr migraciones |
| 3 | [02](02-rails-fundamentos.md) | ActiveRecord: asociaciones, validaciones, scopes | Consola `rails c` con seeds |
| 4 | [03](03-dominio-parking.md) | Modelado del dominio parking | Dibujar el ERD de memoria |
| 5 | [04](04-api-rest-rails.md) | API REST: controllers, serialización, errores | Probar endpoints con `curl` |
| 6 | [05](05-testing-rspec.md) | Testing con RSpec + FactoryBot | Correr y extender los specs |
| 7 | [06](06-react-fundamentos.md) | React: componentes, hooks, fetch | Leer `frontend/src` |
| 8 | [07](07-integracion-full-stack.md) | Integración full-stack: CORS, proxy, flujos | Correr ambos servers, flujo completo |
| 9 | [09](09-system-design-parking.md) | System design: parking a escala FLASH | Diseñar en pizarra 45 min |
| 10 | [08](08-preguntas-entrevista.md) | Simulacro de entrevista | Responder todo en voz alta |

**¿Tienes menos días?** Prioriza: 02 → 04 → 08 → 09. La mayoría de las entrevistas Rails giran alrededor de ActiveRecord, diseño de API y un poco de arquitectura.

## Qué evalúa una entrevista Rails típica

1. **ActiveRecord con criterio** — asociaciones correctas, N+1, validaciones vs constraints de DB.
2. **Convenciones Rails** — RESTful routing, fat model / skinny controller, service objects.
3. **Diseño de API** — status codes, serialización, versionado, manejo de errores.
4. **Testing** — qué testear y por qué, no solo cómo.
5. **Trade-offs** — "¿por qué un service object y no un callback?" Importa el *porqué*.
6. **Live coding** — agregar un endpoint o feature pequeña a una app existente (¡este repo es tu gimnasio!).

## El proyecto ParkFlow en 30 segundos (tu elevator pitch)

> "ParkFlow es una API Rails 7.2 + frontend React que modela el core de un negocio como FlashParking: **garages** con capacidad, **vehículos** identificados por placa, **sesiones de parking** ticketless (check-in/check-out) y **tarifas** por garage. El cobro se calcula en un service object (`FeeCalculator`) con redondeo por hora y tope diario. El frontend muestra ocupación en tiempo real y permite operar check-ins. Tiene specs de modelos, requests y servicios con RSpec."

Poder decir esto con soltura ya te diferencia del 80% de candidatos.
