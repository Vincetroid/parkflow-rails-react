FactoryBot.define do
  factory :vehicle do
    # sequence evita chocar con el índice único de placa entre tests
    sequence(:license_plate) { |n| "TST-#{n.to_s.rjust(3, '0')}" }
    ev { false }
  end
end
