FactoryBot.define do
  # Regla de oro: la factory MÍNIMA válida. Variantes via traits.
  factory :garage do
    sequence(:name) { |n| "Garage #{n}" }
    address { "Av. Siempre Viva 742" }
    capacity { 50 }
    ev_spots { 5 }

    trait :with_rate do
      after(:create) { |garage| create(:rate, garage: garage) }
    end

    trait :full do
      capacity { 1 }
      after(:create) { |garage| create(:parking_session, garage: garage) }
    end
  end
end
