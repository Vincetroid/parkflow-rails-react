// Único módulo que sabe de HTTP. Los componentes llaman funciones de dominio
// (checkInVehicle, fetchGarages), nunca fetch directo: cambiar de fetch a
// axios (o mockear en tests) = tocar solo este archivo.

export class ApiError extends Error {
  constructor(message, status) {
    super(message)
    this.name = 'ApiError'
    this.status = status
  }
}

async function request(path, options = {}) {
  const res = await fetch(path, {
    headers: { 'Content-Type': 'application/json' },
    ...options,
  })

  // Ojo (pregunta de entrevista): fetch NO rechaza en 4xx/5xx, solo en
  // fallos de red. Hay que chequear res.ok a mano.
  const body = res.status === 204 ? null : await res.json().catch(() => null)

  if (!res.ok) {
    const message = body?.errors?.join(', ') || res.statusText
    throw new ApiError(message, res.status)
  }

  return body
}

export const fetchGarages = () => request('/api/v1/garages')

export const fetchActiveSessions = () =>
  request('/api/v1/parking_sessions?status=active')

export const checkInVehicle = ({ garageId, licensePlate, ev }) =>
  request('/api/v1/parking_sessions', {
    method: 'POST',
    body: JSON.stringify({
      parking_session: { garage_id: garageId, license_plate: licensePlate, ev },
    }),
  })

export const checkOutSession = (sessionId) =>
  request(`/api/v1/parking_sessions/${sessionId}/checkout`, { method: 'PATCH' })

// El backend maneja dinero en centavos (integer); formatear es trabajo del front.
export const formatMoney = (cents) =>
  cents == null ? '—' : `$${(cents / 100).toFixed(2)}`
