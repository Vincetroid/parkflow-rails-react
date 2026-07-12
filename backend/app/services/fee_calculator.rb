# Calcula el importe (en centavos) de una sesión de parking.
#
# Política de precios (como un garage real):
#   - Se cobra por hora o fracción (61 min => 2 horas). Mínimo 1 hora.
#   - Si la tarifa tiene tope diario, cada bloque de 24h se capea a ese tope.
#
# ¿Por qué un service object y no un método del modelo? Esta lógica depende
# de sesión + tarifa + reloj, crece con el negocio (descuentos, validaciones,
# precios por demanda) y queremos testearla aislada. El modelo guarda estado;
# el servicio ejecuta el caso de uso. (Ver docs/03.)
class FeeCalculator
  MINUTES_PER_HOUR = 60
  HOURS_PER_DAY = 24

  def initialize(session:, exit_time: Time.current, rate: nil)
    @session = session
    @exit_time = exit_time
    @rate = rate || session.garage.active_rate
  end

  def call
    raise ArgumentError, "El garage no tiene tarifa activa" if rate.nil?
    raise ArgumentError, "exit_time no puede ser anterior a entered_at" if exit_time < session.entered_at

    return billable_hours * rate.hourly_cents if rate.daily_max_cents.nil?

    full_days, remainder_hours = billable_hours.divmod(HOURS_PER_DAY)
    remainder_cents = [ remainder_hours * rate.hourly_cents, rate.daily_max_cents ].min

    full_days * rate.daily_max_cents + remainder_cents
  end

  private

  attr_reader :session, :exit_time, :rate

  # Hora o fracción: redondeo SIEMPRE hacia arriba, mínimo 1.
  def billable_hours
    minutes = ((exit_time - session.entered_at) / MINUTES_PER_HOUR).ceil
    [ (minutes / MINUTES_PER_HOUR.to_f).ceil, 1 ].max
  end
end
