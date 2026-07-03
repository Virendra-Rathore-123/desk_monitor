FactoryBot.define do
  factory :camera do
    sequence(:name) { |n| "Camera #{n}" }
    location { "Floor 1" }
    rtsp_url { "rtsp://192.168.1.100:554/stream" }
    status { :online }
  end
end
