require "rails_helper"

RSpec.describe "Api::V1::Detections", type: :request do
  let(:headers) { { "X-Detection-Api-Key" => "dev-detection-key" } }
  let(:employee) { create(:employee) }
  let(:camera) { create(:camera) }
  let(:desk) { create(:desk, camera: camera) }

  describe "POST /api/v1/detections" do
    it "accepts detection events without admin auth" do
      post "/api/v1/detections", params: {
        employee_id: employee.id,
        camera_id: camera.id,
        desk_id: desk.id,
        status: "present",
        confidence: 0.95,
        detected_at: "2026-07-03T10:30:00Z"
      }, headers: headers

      expect(response).to have_http_status(:created)
      json = JSON.parse(response.body)
      expect(json["detection"]["status"]).to eq("present")
    end
  end
end
