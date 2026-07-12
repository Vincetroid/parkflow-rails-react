# Datos de desarrollo: 3 garages estilo FLASH (centro, aeropuerto, estadio),
# vehículos y sesiones activas + historial cobrado.
# Correr con: bin/rails db:seed (idempotente: limpia y vuelve a sembrar).

puts "🌱 Sembrando ParkFlow..."

ParkingSession.destroy_all
Rate.destroy_all
Vehicle.destroy_all
Garage.destroy_all

downtown = Garage.create!(name: "Garage Centro Histórico", address: "Av. Juárez 100, Centro", capacity: 60, ev_spots: 8)
airport  = Garage.create!(name: "Aeropuerto Terminal 1", address: "Cam. al Aeropuerto s/n", capacity: 200, ev_spots: 20)
stadium  = Garage.create!(name: "Estadio Norte — Lote B", address: "Calz. de los Deportes 55", capacity: 120, ev_spots: 6)

Rate.create!(garage: downtown, name: "Tarifa general", hourly_cents: 300, daily_max_cents: 2400)
Rate.create!(garage: airport,  name: "Tarifa aeropuerto", hourly_cents: 500, daily_max_cents: 3500)
Rate.create!(garage: stadium,  name: "Tarifa evento", hourly_cents: 400, daily_max_cents: nil) # sin tope

plates = %w[ABC-123 XYZ-789 JKL-456 EVX-001 MNO-222 QRS-333 TUV-444 GHI-555]
vehicles = plates.each_with_index.map do |plate, i|
  Vehicle.create!(license_plate: plate, ev: (i % 4).zero?)
end

# Autos actualmente estacionados (sesiones activas)
[
  [ downtown, vehicles[0], 2.5 ],
  [ downtown, vehicles[1], 0.4 ],
  [ airport,  vehicles[2], 26.0 ], # lleva más de un día: probará el tope diario al salir
  [ stadium,  vehicles[3], 1.2 ]
].each do |garage, vehicle, hours_ago|
  ParkingSession.create!(garage: garage, vehicle: vehicle, entered_at: hours_ago.hours.ago)
end

# Historial: sesiones ya cobradas (el monto lo calcula el mismo FeeCalculator
# de producción — los seeds también respetan las reglas de negocio).
[
  [ downtown, vehicles[4], 8.0, 3.0 ],
  [ airport,  vehicles[5], 30.0, 26.0 ],
  [ stadium,  vehicles[6], 6.0, 4.0 ],
  [ downtown, vehicles[7], 26.0, 2.0 ]
].each do |garage, vehicle, started_hours_ago, duration_hours|
  entered = started_hours_ago.hours.ago
  exited  = entered + duration_hours.hours

  session = ParkingSession.create!(garage: garage, vehicle: vehicle, entered_at: entered)
  amount  = FeeCalculator.new(session: session, exit_time: exited).call
  session.update!(status: :completed, exited_at: exited, amount_cents: amount)
end

puts "✅ #{Garage.count} garages, #{Vehicle.count} vehículos, " \
     "#{ParkingSession.active.count} sesiones activas, " \
     "#{ParkingSession.completed.count} completadas."
