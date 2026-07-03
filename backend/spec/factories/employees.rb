FactoryBot.define do
  factory :employee do
    sequence(:name) { |n| "Employee #{n}" }
    sequence(:employee_id) { |n| "EMP#{format('%03d', n)}" }
    sequence(:email) { |n| "employee#{n}@example.com" }
    department { "Engineering" }
  end
end
