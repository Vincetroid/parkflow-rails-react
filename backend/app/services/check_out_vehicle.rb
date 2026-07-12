# Caso de uso: el vehículo sale; cerramos la sesión y calculamos el cobro.
#
# `with_lock` (lock pesimista + transacción) evita el doble cobro si llegan
# dos checkouts simultáneos del mismo vehículo: el segundo espera el lock,
# re-lee la sesión ya completada y devuelve conflicto (HTTP 409).
class CheckOutVehicle
  Result = Struct.new(:session, :errors, :conflict, keyword_init: true) do
    def success? = errors.empty?
    def conflict? = !!conflict
  end

  def self.call(**kwargs) = new(**kwargs).call

  def initialize(session:, exit_time: Time.current)
    @session = session
    @exit_time = exit_time
  end

  def call
    already_completed = false

    session.with_lock do
      if session.completed?
        already_completed = true
      else
        amount = FeeCalculator.new(session: session, exit_time: exit_time).call
        session.update!(status: :completed, exited_at: exit_time, amount_cents: amount)
      end
    end

    if already_completed
      Result.new(session: session, errors: [ "La sesión ya fue cerrada" ], conflict: true)
    else
      Result.new(session: session, errors: [], conflict: false)
    end
  rescue ArgumentError => e
    Result.new(session: session, errors: [ e.message ], conflict: false)
  end

  private

  attr_reader :session, :exit_time
end
