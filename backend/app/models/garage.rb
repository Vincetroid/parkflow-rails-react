# Un garage físico operado por la plataforma (piensa: una ubicación FLASH).
class Garage < ApplicationRecord
  has_many :rates, dependent: :destroy
  has_many :parking_sessions, dependent: :destroy
  # N-a-N con datos propios en la tabla intermedia => has_many :through
  has_many :vehicles, through: :parking_sessions

  validates :name, presence: true
  validates :capacity, numericality: { only_integer: true, greater_than: 0 }
  validates :ev_spots, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  # La ocupación se DERIVA de las sesiones activas en vez de mantener un
  # contador a mano: un contador manual se desincroniza; el dato fuente no.
  # A gran escala se cachearía (Redis / counter_cache) — ver docs/09.
  def occupancy
    parking_sessions.active.count
  end

  def full?
    occupancy >= capacity
  end

  def active_rate
    rates.active.first
  end

  def as_api_json
    {
      id: id,
      name: name,
      address: address,
      capacity: capacity,
      ev_spots: ev_spots,
      occupancy: occupancy,
      available: capacity - occupancy,
      hourly_cents: active_rate&.hourly_cents
    }
  end
end
