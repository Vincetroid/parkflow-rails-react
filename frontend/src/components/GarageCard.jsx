// Medidor de ocupación: el color comunica estado (reservado: ok/alerta/crítico)
// pero el valor SIEMPRE va también en texto — nunca color solo.
function occupancyLevel(pct) {
  if (pct >= 90) return 'critical'
  if (pct >= 70) return 'warning'
  return 'ok'
}

export default function GarageCard({ garage }) {
  const pct = Math.round((garage.occupancy / garage.capacity) * 100)
  const level = occupancyLevel(pct)

  return (
    <article className="garage-card">
      <header>
        <h3>{garage.name}</h3>
        <span className="garage-address">{garage.address}</span>
      </header>

      <div className="meter" role="meter" aria-valuenow={garage.occupancy}
           aria-valuemin={0} aria-valuemax={garage.capacity}
           aria-label={`Ocupación de ${garage.name}`}>
        <div className={`meter-fill meter-${level}`} style={{ width: `${Math.min(pct, 100)}%` }} />
      </div>

      <div className="garage-stats">
        <span className="stat-value">{garage.occupancy}/{garage.capacity}</span>
        <span className="stat-label">· {pct}% ocupado</span>
        <span className="stat-spacer" />
        <span className="stat-label">{garage.available} libres</span>
      </div>

      <footer className="garage-meta">
        <span>⚡ {garage.ev_spots} EV</span>
        {garage.hourly_cents != null && (
          <span>${(garage.hourly_cents / 100).toFixed(2)}/hora</span>
        )}
      </footer>
    </article>
  )
}
