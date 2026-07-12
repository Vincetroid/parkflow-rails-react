# Be sure to restart your server when you modify this file.

# CORS: el navegador bloquea respuestas cross-origin salvo que la API las
# permita explícitamente. React (5173) y Rails (3000) son orígenes distintos.
# En desarrollo además usamos el proxy de Vite (mismo origen aparente), pero
# dejamos CORS configurado para poder llamar a la API directo.
# En producción: reemplaza por tu dominio exacto. Nunca "*" si usas credenciales.
Rails.application.config.middleware.insert_before 0, Rack::Cors do
  allow do
    origins "http://localhost:5173", "http://127.0.0.1:5173"

    resource "/api/*",
      headers: :any,
      methods: [ :get, :post, :put, :patch, :delete, :options, :head ]
  end
end
