module Api
  module V1
    class GaragesController < ApplicationController
      # GET /api/v1/garages
      def index
        garages = Garage.includes(:rates).order(:name)
        render json: garages.map(&:as_api_json)
      end

      # GET /api/v1/garages/:id — detalle con tarifas y sesiones activas
      def show
        garage = Garage.find(params[:id]) # RecordNotFound => 404 via rescue_from

        render json: garage.as_api_json.merge(
          rates: garage.rates.active.map do |rate|
            { id: rate.id, name: rate.name, hourly_cents: rate.hourly_cents, daily_max_cents: rate.daily_max_cents }
          end,
          active_sessions: garage.parking_sessions.active
                                 .includes(:vehicle, :garage) # evita N+1 al serializar
                                 .recent_first
                                 .map(&:as_api_json)
        )
      end
    end
  end
end
