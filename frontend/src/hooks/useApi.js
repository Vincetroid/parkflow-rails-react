import { useCallback, useEffect, useState } from 'react'

// Custom hook: encapsula el trío loading / error / data de todo fetch.
// `fetcher` debe ser una referencia estable (función de módulo, ej.
// fetchGarages) — si fuera una arrow inline, cambiaría en cada render y
// el efecto entraría en loop.
export function useApi(fetcher) {
  const [data, setData] = useState(null)
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState(null)
  const [tick, setTick] = useState(0)

  useEffect(() => {
    let cancelled = false
    setLoading(true)
    setError(null)

    fetcher()
      .then((result) => { if (!cancelled) setData(result) })
      .catch((err) => { if (!cancelled) setError(err) })
      .finally(() => { if (!cancelled) setLoading(false) })

    // Cleanup: si el componente se desmonta a mitad del fetch, no llamamos
    // setState sobre un componente muerto.
    return () => { cancelled = true }
  }, [fetcher, tick])

  const refetch = useCallback(() => setTick((t) => t + 1), [])

  return { data, loading, error, refetch }
}
