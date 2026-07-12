# Un vehículo identificado por placa (como lo leería una cámara LPR).
class Vehicle < ApplicationRecord
  has_many :parking_sessions, dependent: :destroy
  has_many :garages, through: :parking_sessions

  # La placa se normaliza ANTES de validar/guardar/consultar (Rails 7.1+):
  # "  abc-123 " y "ABC-123" son el mismo vehículo.
  normalizes :license_plate, with: ->(plate) { plate.strip.upcase }

  validates :license_plate, presence: true, uniqueness: true

  def parked?
    parking_sessions.active.exists?
  end
end
