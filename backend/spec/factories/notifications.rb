FactoryBot.define do
  factory :notification do
    message { "John has been away for more than 5 minutes." }
    notification_type { "attendance" }
  end
end
