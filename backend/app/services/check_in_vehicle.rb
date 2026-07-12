# Caso de uso: un vehículo entra al garage (la cámara LPR leyó la placa,
# o el operador la capturó a mano).
#
# Devuelve un Result explícito en vez de lanzar excepciones: los fallos de
# negocio (garage lleno, doble check-in) son flujos esperados, no errores.
class CheckInVehicle
  Result = Struct.new(:session, :errors, keyword_init: true) do
    def success? = errors.empty?
  end

  def self.call(**kwargs) = new(**kwargs).call

  def initialize(garage:, license_plate:, ev: false)
    @garage = garage
    @license_plate = license_plate
    @ev = ev
  end

  def call
    return Result.new(session: nil, errors: [ "license_plate es requerido" ]) if license_plate.blank?

    # find_or_create_by: la placa ya normalizada (modelo) actúa de identidad.
    vehicle = Vehicle.find_or_create_by(license_plate: license_plate) { |v| v.ev = ev }
    return Result.new(session: nil, errors: vehicle.errors.full_messages) unless vehicle.persisted?

    session = ParkingSession.new(garage: garage, vehicle: vehicle, entered_at: Time.current)

    if session.save
      Result.new(session: session, errors: [])
    else
      Result.new(session: nil, errors: session.errors.full_messages)
    end
  end

  private

  attr_reader :garage, :license_plate, :ev
end
