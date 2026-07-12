require "rails_helper"

RSpec.describe ParkingSession, type: :model do
  it "tiene una factory válida" do
    expect(build(:parking_session)).to be_valid
  end

  describe "capacidad del garage" do
    it "rechaza el check-in si el garage está lleno" do
      garage = create(:garage, :full)

      session = build(:parking_session, garage: garage)

      expect(session).not_to be_valid
      expect(session.errors[:base]).to include(a_string_matching(/lleno/i))
    end

    it "acepta el check-in si hay lugares libres" do
      garage = create(:garage, capacity: 2)
      create(:parking_session, garage: garage)

      session = build(:parking_session, garage: garage)

      expect(session).to be_valid
    end
  end

  describe "doble check-in" do
    it "rechaza una segunda sesión activa del mismo vehículo" do
      vehicle = create(:vehicle)
      create(:parking_session, vehicle: vehicle)

      session = build(:parking_session, vehicle: vehicle)

      expect(session).not_to be_valid
      expect(session.errors[:base]).to include(a_string_matching(/sesión activa/i))
    end

    it "permite una nueva sesión si la anterior ya se completó" do
      vehicle = create(:vehicle)
      create(:parking_session, :completed, vehicle: vehicle)

      session = build(:parking_session, vehicle: vehicle)

      expect(session).to be_valid
    end
  end

  describe "#duration_minutes" do
    it "usa exited_at cuando la sesión está cerrada" do
      session = build(:parking_session, entered_at: Time.zone.local(2026, 7, 1, 10, 0),
                                        exited_at: Time.zone.local(2026, 7, 1, 11, 30))

      expect(session.duration_minutes).to eq(90)
    end

    it "usa el reloj actual cuando sigue activa" do
      freeze_time do
        session = build(:parking_session, entered_at: 45.minutes.ago)

        expect(session.duration_minutes).to eq(45)
      end
    end
  end
end
