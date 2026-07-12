FactoryBot.define do
  factory :rate do
    garage
    name { "Tarifa general" }
    hourly_cents { 300 }
    daily_max_cents { 2400 }
    active { true }

    trait :no_daily_max do
      daily_max_cents { nil }
    end
  end
end
