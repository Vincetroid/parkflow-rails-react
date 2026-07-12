require "rails_helper"

RSpec.describe "Api::V1::Garages", type: :request do
  describe "GET /api/v1/garages" do
    it "lista los garages con su ocupación en vivo" do
      garage = create(:garage, :with_rate, capacity: 10)
      create_list(:parking_session, 3, garage: garage)

      get "/api/v1/garages"

      expect(response).to have_http_status(:ok)
      body = response.parsed_body
      expect(body.size).to eq(1)
      expect(body.first).to include(
        "name" => garage.name,
        "capacity" => 10,
        "occupancy" => 3,
        "available" => 7
      )
    end
  end

  describe "GET /api/v1/garages/:id" do
    it "incluye tarifas y sesiones activas" do
      garage = create(:garage, :with_rate)
      session = create(:parking_session, garage: garage)

      get "/api/v1/garages/#{garage.id}"

      expect(response).to have_http_status(:ok)
      body = response.parsed_body
      expect(body["rates"].first["hourly_cents"]).to eq(300)
      expect(body["active_sessions"].map { |s| s["id"] }).to eq([ session.id ])
    end

    it "responde 404 con shape de error consistente si no existe" do
      get "/api/v1/garages/999999"

      expect(response).to have_http_status(:not_found)
      expect(response.parsed_body).to have_key("errors")
    end
  end
end
