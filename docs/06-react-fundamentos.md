# ⚛️ Módulo 06 — React para el candidato Rails

Muchas vacantes Rails piden React "del otro lado de la API". No necesitas ser experto en React: necesitas **componentes limpios, hooks bien usados y fetch con estados**. Todo el código está en [frontend/src](../frontend/src).

## 1. Modelo mental

- Un componente = **función que recibe props y devuelve JSX**.
- El estado cambia → React **re-renderiza** ese componente (y sus hijos). Tú no tocas el DOM.
- Datos fluyen **hacia abajo** (props); eventos suben **hacia arriba** (callbacks).

```jsx
function GarageCard({ garage, onSelect }) {          // recibe datos + callback
  const pct = Math.round((garage.occupancy / garage.capacity) * 100)
  return (
    <button className="garage-card" onClick={() => onSelect(garage.id)}>
      <h3>{garage.name}</h3>
      <span>{garage.occupancy}/{garage.capacity} · {pct}%</span>
    </button>
  )
}
```

## 2. `useState`: estado local

```jsx
const [plate, setPlate] = useState("")

<input value={plate} onChange={(e) => setPlate(e.target.value)} />
```

- **Controlled input**: el valor vive en el estado de React, no en el DOM — así validas/limpias en un solo lugar.
- El estado es **inmutable**: `setSessions([...sessions, nueva])`, nunca `sessions.push(nueva)` (React no detecta mutaciones — compara referencias).

## 3. `useEffect`: efectos secundarios (fetch, timers)

```jsx
useEffect(() => {
  let cancelled = false
  fetchGarages().then((data) => { if (!cancelled) setGarages(data) })
  return () => { cancelled = true }   // cleanup: evita setState tras desmontar
}, [])   // [] = solo al montar; [id] = cada vez que cambie id
```

Preguntas típicas:
- *"¿Qué pasa si omites el array de dependencias?"* → el efecto corre en **cada render** (con fetch + setState: loop infinito).
- *"¿Para qué sirve el return?"* → **cleanup** al desmontar o antes de re-ejecutar (cancelar timers, subscripciones).

## 4. Los 3 estados de todo fetch: loading / error / data

El patrón que SIEMPRE debes mostrar en entrevista ([useApi.js](../frontend/src/hooks/useApi.js)):

```jsx
const [data, setData] = useState(null)
const [loading, setLoading] = useState(true)
const [error, setError] = useState(null)
```

UI: `if (loading) return <Spinner/>` → `if (error) return <ErrorBox/>` → render con data. Olvidar loading/error = señal de junior.

## 5. Custom hooks: reutilizar lógica con estado

Extraemos el patrón anterior a `useApi(fetcher)` y lo usamos en el dashboard. Un custom hook es solo una función `use*` que llama otros hooks — la forma idiomática de DRY en React (los hooks no se pueden llamar dentro de ifs/loops: **reglas de hooks**).

## 6. Levantar estado (lifting state up)

En [App.jsx](../frontend/src/App.jsx): al hacer check-in (formulario) debe refrescarse la lista de sesiones Y la ocupación del dashboard. La solución: el estado compartido vive en el **ancestro común** (`App`) y baja por props; los hijos avisan con callbacks (`onCheckIn`).

Si la app creciera: Context (evitar *prop drilling*), o React Query/SWR para estado de servidor (di que el estado de servidor y el de UI son problemas distintos — puntazo).

## 7. Listas y keys

```jsx
{sessions.map((s) => <SessionRow key={s.id} session={s} />)}
```

`key` estable (id de DB, **no el índice**) → React reconcilia bien al insertar/borrar. Con índice como key, borrar el primer elemento re-renderiza todos y mezcla estado.

## 8. Vite y el proxy a Rails

[vite.config.js](../frontend/vite.config.js) redirige `/api/*` → `localhost:3000`: el navegador ve un solo origen en dev (adiós CORS local) y el código usa rutas relativas (`fetch("/api/v1/garages")`) que funcionan igual en producción detrás de un reverse proxy.

## ✅ Checklist

- [ ] Explico props vs state y el flujo unidireccional
- [ ] Uso useEffect con dependencias y cleanup correctamente
- [ ] Escribo el patrón loading/error/data de memoria
- [ ] Sé por qué key={index} es mala idea
- [ ] Explico qué hace el proxy de Vite y qué problema evita

**Siguiente:** [Módulo 07 — Integración full-stack](07-integracion-full-stack.md)
