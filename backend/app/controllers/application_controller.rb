class ApplicationController < ActionController::API
  # Manejo de errores centralizado: toda la API responde errores con el
  # mismo shape `{ errors: [...] }` y el status correcto.
  rescue_from ActiveRecord::RecordNotFound do |e|
    render json: { errors: [ e.message ] }, status: :not_found
  end

  rescue_from ActionController::ParameterMissing do |e|
    render json: { errors: [ e.message ] }, status: :bad_request
  end
end
