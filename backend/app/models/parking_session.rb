# El corazón del dominio: el evento facturable de un vehículo dentro de un
# garage (la "transacción" del negocio). Es la join table Garage<->Vehicle
# con vida propia: por eso existe como modelo y no como HABTM.
class ParkingSession < ApplicationRecord
  belongs_to :garage
  belongs_to :vehicle

  # Máquina de estados mínima: active --(checkout)--> completed
  enum :status, { active: 0, completed: 1 }

  validates :entered_at, presence: true
  # Reglas de negocio que cruzan registros => validaciones custom.
  # Primera línea de defensa; la concurrencia seria se maneja con locks (docs/09).
  validate :garage_has_capacity, on: :create
  validate :vehicle_not_already_parked, on: :create

  scope :recent_first, -> { order(entered_at: :desc) }

  def duration_minutes
    reference = exited_at || Time.current
    ((reference - entered_at) / 60).round
  end

  def as_api_json
    {
      id: id,
      status: status,
      license_plate: vehicle.license_plate,
      ev: vehicle.ev,
      garage: { id: garage.id, name: garage.name },
      entered_at: entered_at,
      exited_at: exited_at,
      duration_minutes: duration_minutes,
      amount_cents: amount_cents
    }
  end

  private

  def garage_has_capacity
    return if garage.blank?

    errors.add(:base, "El garage #{garage.name} está lleno") if garage.full?
  end

  def vehicle_not_already_parked
    return if vehicle.blank?

    if vehicle.parking_sessions.active.where.not(id: id).exists?
      errors.add(:base, "El vehículo #{vehicle.license_plate} ya tiene una sesión activa")
    end
  end
end
