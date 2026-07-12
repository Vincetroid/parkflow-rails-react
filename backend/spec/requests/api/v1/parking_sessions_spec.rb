require "rails_helper"

RSpec.describe "Api::V1::ParkingSessions", type: :request do
  let(:garage) { create(:garage, :with_rate) }

  describe "POST /api/v1/parking_sessions (check-in)" do
    it "crea la sesión y el vehículo con la placa normalizada" do
      post "/api/v1/parking_sessions",
           params: { parking_session: { garage_id: garage.id, license_plate: " new-777 " } },
           as: :json

      expect(response).to have_http_status(:created)
      body = response.parsed_body
      expect(body["license_plate"]).to eq("NEW-777")
      expect(body["status"]).to eq("active")
      expect(Vehicle.count).to eq(1)
    end

    it "responde 422 si el garage está lleno" do
      full_garage = create(:garage, :full)

      post "/api/v1/parking_sessions",
           params: { parking_session: { garage_id: full_garage.id, license_plate: "AAA-111" } },
           as: :json

      # 422 numérico: Rack 3 renombró :unprocessable_entity a :unprocessable_content
      expect(response).to have_http_status(422)
      expect(response.parsed_body["errors"].join).to match(/lleno/i)
    end

    it "responde 422 si el vehículo ya está estacionado" do
      vehicle = create(:vehicle, license_plate: "BBB-222")
      create(:parking_session, vehicle: vehicle)

      post "/api/v1/parking_sessions",
           params: { parking_session: { garage_id: garage.id, license_plate: "bbb-222" } },
           as: :json

      expect(response).to have_http_status(422)
    end

    it "responde 400 si falta el objeto parking_session (strong params)" do
      post "/api/v1/parking_sessions", params: { placa: "X" }, as: :json

      expect(response).to have_http_status(:bad_request)
    end
  end

  describe "PATCH /api/v1/parking_sessions/:id/checkout" do
    before { travel_to Time.zone.local(2026, 7, 1, 12, 0) }
    after { travel_back }

    it "cierra la sesión y calcula el monto (2h * $3.00 = 600 centavos)" do
      session = create(:parking_session, garage: garage, entered_at: 2.hours.ago)

      patch "/api/v1/parking_sessions/#{session.id}/checkout"

      expect(response).to have_http_status(:ok)
      body = response.parsed_body
      expect(body["status"]).to eq("completed")
      expect(body["amount_cents"]).to eq(600)
      expect(body["duration_minutes"]).to eq(120)
    end

    it "responde 409 si la sesión ya estaba cerrada (idempotencia del cobro)" do
      session = create(:parking_session, garage: garage, entered_at: 2.hours.ago)

      patch "/api/v1/parking_sessions/#{session.id}/checkout"
      patch "/api/v1/parking_sessions/#{session.id}/checkout"

      expect(response).to have_http_status(:conflict)
      expect(session.reload.amount_cents).to eq(600) # el monto no cambió
    end
  end

  describe "GET /api/v1/parking_sessions" do
    it "filtra por status" do
      create(:parking_session, garage: garage)
      create(:parking_session, :completed, garage: garage)

      get "/api/v1/parking_sessions", params: { status: "active" }

      body = response.parsed_body
      expect(body.size).to eq(1)
      expect(body.first["status"]).to eq("active")
    end
  end
end
