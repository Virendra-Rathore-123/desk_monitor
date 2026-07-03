FactoryBot.define do
  factory :desk do
    sequence(:desk_name) { |n| "Desk #{n}" }
    association :camera
    polygon_coordinates { [{ "x" => 10, "y" => 20 }, { "x" => 100, "y" => 20 }, { "x" => 100, "y" => 80 }] }
    status { :active }
  end
end
