FactoryBot.define do
  factory :jwt_denylist do
    jti { "MyString" }
    exp { "2026-07-03 16:01:23" }
  end
end
