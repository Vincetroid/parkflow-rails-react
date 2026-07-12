import { useState } from 'react'
import { checkOutSession, formatMoney } from '../api/client'

const timeFormat = new Intl.DateTimeFormat('es-MX', { hour: '2-digit', minute: '2-digit' })

export default function SessionsTable({ sessions, onCheckout }) {
  const [busyId, setBusyId] = useState(null)
  const [receipt, setReceipt] = useState(null)
  const [error, setError] = useState(null)

  async function handleCheckout(session) {
    setBusyId(session.id)
    setError(null)
    try {
      // Update pesimista: el monto lo decide el server; esperamos su respuesta.
      const closed = await checkOutSession(session.id)
      setReceipt(closed)
      onCheckout(closed)
    } catch (err) {
      setError(`${session.license_plate}: ${err.message}`)
    } finally {
      setBusyId(null)
    }
  }

  return (
    <section className="panel">
      <h2>Sesiones activas ({sessions.length})</h2>

      {receipt && (
        <p className="receipt-box">
          🧾 {receipt.license_plate} · {receipt.duration_minutes} min ·{' '}
          <strong>{formatMoney(receipt.amount_cents)}</strong>
        </p>
      )}
      {error && <p className="error-box" role="alert">{error}</p>}

      {sessions.length === 0 ? (
        <p className="empty">No hay vehículos estacionados.</p>
      ) : (
        <div className="table-scroll">
          <table>
            <thead>
              <tr>
                <th>Placa</th>
                <th>Garage</th>
                <th>Entrada</th>
                <th>Min</th>
                <th></th>
              </tr>
            </thead>
            <tbody>
              {sessions.map((s) => (
                <tr key={s.id}>
                  <td className="plate">
                    {s.license_plate} {s.ev && <span title="Eléctrico">⚡</span>}
                  </td>
                  <td>{s.garage.name}</td>
                  <td>{timeFormat.format(new Date(s.entered_at))}</td>
                  <td>{s.duration_minutes}</td>
                  <td>
                    <button
                      className="secondary"
                      disabled={busyId === s.id}
                      onClick={() => handleCheckout(s)}
                    >
                      {busyId === s.id ? '…' : 'Checkout'}
                    </button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
    </section>
  )
}
