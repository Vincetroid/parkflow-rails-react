import { fetchGarages, fetchActiveSessions } from './api/client'
import { useApi } from './hooks/useApi'
import GarageCard from './components/GarageCard'
import CheckInForm from './components/CheckInForm'
import SessionsTable from './components/SessionsTable'
import './App.css'

export default function App() {
  // Estado compartido "levantado" al ancestro común: un check-in debe
  // refrescar tanto la ocupación (cards) como la tabla de sesiones.
  const garages = useApi(fetchGarages)
  const sessions = useApi(fetchActiveSessions)

  function refreshAll() {
    garages.refetch()
    sessions.refetch()
  }

  return (
    <div className="app">
      <header className="app-header">
        <h1>🅿️ ParkFlow</h1>
        <p>Panel de operaciones — demo de aprendizaje Rails + React</p>
      </header>

      {/* Los 3 estados de todo fetch: loading → error → data */}
      {garages.loading && <p className="empty">Cargando garages…</p>}
      {garages.error && (
        <p className="error-box">
          No pude cargar los garages: {garages.error.message}. ¿Está corriendo
          la API? (<code>cd backend && bin/rails s</code>)
        </p>
      )}

      {garages.data && (
        <>
          <section className="garage-grid">
            {garages.data.map((garage) => (
              <GarageCard key={garage.id} garage={garage} />
            ))}
          </section>

          <div className="columns">
            <CheckInForm garages={garages.data} onSuccess={refreshAll} />
            <SessionsTable sessions={sessions.data ?? []} onCheckout={refreshAll} />
          </div>
        </>
      )}

      <footer className="app-footer">
        Proyecto de estudio para entrevistas técnicas · dominio inspirado en la
        industria de parking (FlashParking) · no afiliado
      </footer>
    </div>
  )
}
