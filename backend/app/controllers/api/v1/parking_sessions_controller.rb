module Api
  module V1
    class ParkingSessionsController < ApplicationController
      # GET /api/v1/parking_sessions?status=active&garage_id=1
      def index
        sessions = ParkingSession.includes(:vehicle, :garage).recent_first
        sessions = sessions.where(status: params[:status]) if params[:status].present?
        sessions = sessions.where(garage_id: params[:garage_id]) if params[:garage_id].present?

        render json: sessions.limit(100).map(&:as_api_json)
      end

      # POST /api/v1/parking_sessions  (check-in)
      def create
        garage = Garage.find(session_params[:garage_id])

        result = CheckInVehicle.call(
          garage: garage,
          license_plate: session_params[:license_plate].to_s,
          ev: ActiveModel::Type::Boolean.new.cast(session_params[:ev]) || false
        )

        if result.success?
          render json: result.session.as_api_json, status: :created
        else
          render json: { errors: result.errors }, status: :unprocessable_entity
        end
      end

      # PATCH /api/v1/parking_sessions/:id/checkout
      def checkout
        session = ParkingSession.find(params[:id])
        result = CheckOutVehicle.call(session: session)

        if result.success?
          render json: result.session.as_api_json
        elsif result.conflict?
          render json: { errors: result.errors }, status: :conflict
        else
          render json: { errors: result.errors }, status: :unprocessable_entity
        end
      end

      private

      # Strong params: whitelist explícita contra mass assignment.
      def session_params
        params.require(:parking_session).permit(:garage_id, :license_plate, :ev)
      end
    end
  end
end
