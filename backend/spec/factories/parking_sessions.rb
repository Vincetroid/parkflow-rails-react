FactoryBot.define do
  factory :parking_session do
    garage
    vehicle
    entered_at { 2.hours.ago }
    status { :active }

    trait :completed do
      status { :completed }
      exited_at { 1.hour.ago }
      amount_cents { 300 }
    end
  end
end
