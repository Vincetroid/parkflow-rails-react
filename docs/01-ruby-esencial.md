# 💎 Módulo 01 — Ruby esencial para la entrevista

Rails es Ruby. Si titubeas con bloques o símbolos, se nota de inmediato. Esto es lo mínimo que debes dominar **con fluidez**.

## 1. Todo es un objeto, casi todo es un mensaje

```ruby
5.times { |i| puts i }     # hasta los enteros reciben métodos
"placa".upcase             # => "PLACA"
nil.class                  # => NilClass (nil también es objeto)
```

- Solo `false` y `nil` son *falsy*. **`0` y `""` son truthy** (a diferencia de JS — esto cae en entrevistas).

## 2. Símbolos vs strings

```ruby
:status        # símbolo: inmutable, un solo objeto en memoria, ideal para claves/identificadores
"status"       # string: mutable, cada literal crea un objeto nuevo
```

Regla práctica: símbolos para nombres internos (claves de hash, estados, nombres de métodos), strings para datos.

## 3. Bloques, Procs y Lambdas (pregunta clásica)

```ruby
# Bloque: fragmento de código que se pasa a un método
[1, 2, 3].map { |n| n * 2 }          # => [2, 4, 6]

# yield ejecuta el bloque recibido
def con_log
  puts "antes"
  resultado = yield
  puts "después"
  resultado
end
con_log { 42 }

# Proc y Lambda: bloques "guardados" en objetos
duplica = ->(n) { n * 2 }            # lambda (sintaxis flecha)
duplica.call(5)                       # => 10
```

Diferencias que preguntan:
| | `lambda` | `Proc.new` |
|---|---|---|
| Aridad | Estricta (error si faltan args) | Laxa (rellena con nil) |
| `return` | Sale de la lambda | Sale del **método contenedor** |

## 4. Enumerable: tu caja de herramientas diaria

```ruby
sesiones = [{ placa: "ABC123", horas: 2 }, { placa: "XYZ789", horas: 5 }]

sesiones.map { |s| s[:placa] }              # transforma => ["ABC123", "XYZ789"]
sesiones.select { |s| s[:horas] > 3 }       # filtra
sesiones.sum { |s| s[:horas] }              # => 7
sesiones.sort_by { |s| -s[:horas] }         # ordena desc
sesiones.group_by { |s| s[:horas] > 3 }     # => {false => [...], true => [...]}
sesiones.each_with_object({}) { |s, h| h[s[:placa]] = s[:horas] }
```

`map` vs `each`: `map` **devuelve un array nuevo** con los resultados; `each` devuelve la colección original (se usa por efectos secundarios). Decir esto claro = punto ganado.

## 5. Hashes y el operador de navegación segura

```ruby
tarifa = { hora: 300, tope_diario: 2500 }
tarifa[:hora]                 # => 300
tarifa.fetch(:mes)            # KeyError (fetch explota si falta — bueno para detectar bugs)
tarifa.dig(:extras, :ev)      # nil profundo sin explotar

garage&.nombre                # safe navigation: nil si garage es nil (evita NoMethodError)
```

## 6. Módulos y mixins (la "herencia múltiple" de Ruby)

```ruby
module Facturable
  def total_formateado = "$#{'%.2f' % (monto_cents / 100.0)}"
end

class SesionParking
  include Facturable   # agrega métodos de instancia
end
```

- `include` → métodos de instancia. `extend` → métodos de clase.
- Rails usa esto por todos lados: `ActiveModel::Validations`, concerns (`app/models/concerns`).

## 7. Idioms que te hacen ver senior

```ruby
# Asignación condicional
@garage ||= Garage.find(id)                 # memoización

# Guard clause (en vez de if anidados)
return unless sesion.activa?

# Interpolación, no concatenación
"Garage #{garage.nombre}: #{ocupados}/#{capacidad}"

# Métodos predicado terminan en ?
def llena? = ocupados >= capacidad

# Métodos peligrosos terminan en ! (mutan o lanzan excepción)
sesion.save     # => false si inválida
sesion.save!    # => ActiveRecord::RecordInvalid si inválida

# Struct para objetos-valor rápidos
Punto = Struct.new(:lat, :lng)
```

## 8. Manejo de excepciones

```ruby
begin
  Payment.charge!(session)
rescue PaymentGateway::CardDeclined => e
  # rescata lo MÁS específico posible, nunca `rescue Exception`
  logger.warn("Tarjeta rechazada: #{e.message}")
  raise  # re-lanza si no puedes manejarlo aquí
ensure
  lock.release  # siempre corre
end
```

## ✅ Checklist antes de seguir

- [ ] Explico la diferencia bloque / proc / lambda sin dudar
- [ ] Uso `map`, `select`, `reduce`, `group_by` sin mirar docs
- [ ] Sé por qué `0` es truthy en Ruby
- [ ] Distingo `include` vs `extend`
- [ ] Entiendo la convención `?` y `!` en nombres de métodos

**Siguiente:** [Módulo 02 — Rails fundamentos](02-rails-fundamentos.md)
