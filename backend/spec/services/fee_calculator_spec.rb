require "rails_helper"

RSpec.describe FeeCalculator do
  # Tarifa: $3.00/hora con tope diario de $24.00 (en centavos)
  let(:garage) { create(:garage) }
  let!(:rate) { create(:rate, garage: garage, hourly_cents: 300, daily_max_cents: 2400) }

  def fee_for(minutes)
    entered = Time.zone.local(2026, 7, 1, 10, 0)
    session = create(:parking_session, garage: garage, entered_at: entered)
    described_class.new(session: session, exit_time: entered + minutes.minutes).call
  end

  describe "hora o fracción" do
    it "cobra mínimo 1 hora aunque salga a los 10 minutos" do
      expect(fee_for(10)).to eq(300)
    end

    it "cobra la hora exacta sin redondear de más" do
      expect(fee_for(120)).to eq(600)
    end

    it "redondea la fracción hacia arriba (61 min = 2 horas)" do
      expect(fee_for(61)).to eq(600)
    end
  end

  describe "tope diario" do
    it "capea cada bloque de 24h al máximo diario" do
      # 26h = 1 día (tope 2400) + 2h (600)
      expect(fee_for(26 * 60)).to eq(3000)
    end

    it "no cobra más que el tope aunque las horas sueltas lo excedan" do
      # 8h * 300 = 2400 == tope, 9h seguiría en 2400
      expect(fee_for(9 * 60)).to eq(2400)
    end

    it "cobra sin tope cuando la tarifa no define daily_max_cents" do
      rate.update!(daily_max_cents: nil)

      expect(fee_for(30 * 60)).to eq(30 * 300)
    end
  end

  describe "errores" do
    it "explota si el garage no tiene tarifa activa" do
      rate.update!(active: false)
      session = create(:parking_session, garage: garage, entered_at: 1.hour.ago)

      expect { described_class.new(session: session).call }
        .to raise_error(ArgumentError, /tarifa activa/)
    end

    it "explota si exit_time es anterior a la entrada" do
      session = create(:parking_session, garage: garage, entered_at: Time.current)

      expect { described_class.new(session: session, exit_time: 1.hour.ago).call }
        .to raise_error(ArgumentError, /anterior/)
    end
  end
end
