FactoryBot.define do
  factory :desk_assignment do
    association :employee
    association :desk
    active { true }
  end
end
