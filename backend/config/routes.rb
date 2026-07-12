Rails.application.routes.draw do
  # Healthcheck para load balancers / monitoreo.
  get "up" => "rails/health#show", as: :rails_health_check

  # Versionado por URL desde el día 1: cambiar contratos con clientes ya
  # desplegados (apps móviles, kioscos) es carísimo.
  namespace :api do
    namespace :v1 do
      resources :garages, only: [ :index, :show ]
      resources :parking_sessions, only: [ :index, :create ] do
        member { patch :checkout } # PATCH /api/v1/parking_sessions/:id/checkout
      end
    end
  end
end
