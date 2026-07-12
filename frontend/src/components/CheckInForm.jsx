import { useState } from 'react'
import { checkInVehicle } from '../api/client'

// Formulario controlado: el estado vive en React, no en el DOM.
// La validación aquí es por UX; la de verdad (seguridad) vive en Rails.
export default function CheckInForm({ garages, onSuccess }) {
  const [garageId, setGarageId] = useState('')
  const [plate, setPlate] = useState('')
  const [ev, setEv] = useState(false)
  const [submitting, setSubmitting] = useState(false)
  const [error, setError] = useState(null)

  async function handleSubmit(e) {
    e.preventDefault()
    if (!garageId || !plate.trim()) {
      setError('Elige un garage y escribe la placa')
      return
    }

    setSubmitting(true)
    setError(null)
    try {
      const session = await checkInVehicle({ garageId, licensePlate: plate, ev })
      setPlate('')
      setEv(false)
      onSuccess(session)
    } catch (err) {
      setError(err.message) // 422 del backend: "El garage está lleno", etc.
    } finally {
      setSubmitting(false)
    }
  }

  return (
    <form className="panel" onSubmit={handleSubmit}>
      <h2>Check-in</h2>

      <label>
        Garage
        <select value={garageId} onChange={(e) => setGarageId(e.target.value)}>
          <option value="">— elegir —</option>
          {garages.map((g) => (
            <option key={g.id} value={g.id} disabled={g.available <= 0}>
              {g.name} ({g.available} libres)
            </option>
          ))}
        </select>
      </label>

      <label>
        Placa
        <input
          value={plate}
          onChange={(e) => setPlate(e.target.value)}
          placeholder="ABC-123"
          autoComplete="off"
        />
      </label>

      <label className="checkbox">
        <input type="checkbox" checked={ev} onChange={(e) => setEv(e.target.checked)} />
        Vehículo eléctrico
      </label>

      {error && <p className="error-box" role="alert">{error}</p>}

      <button type="submit" disabled={submitting}>
        {submitting ? 'Registrando…' : 'Registrar entrada'}
      </button>
    </form>
  )
}
