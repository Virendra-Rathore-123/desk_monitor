require "rails_helper"

RSpec.describe "Api::V1::DetectionConfig", type: :request do
  let(:api_key) { "dev-detection-key" }
  let(:headers) { { "X-Detection-Api-Key" => api_key } }

  it "returns cameras and desks with assignments" do
    camera = create(:camera)
    desk = create(:desk, camera: camera)
    employee = create(:employee, name: "John")
    create(:desk_assignment, employee: employee, desk: desk)

    get "/api/v1/detection_config", headers: headers

    expect(response).to have_http_status(:ok)
    json = JSON.parse(response.body)
    expect(json["cameras"].size).to eq(1)
    expect(json["desks"].size).to eq(1)
    expect(json["desks"].first["employee"]["name"]).to eq("John")
  end

  it "returns unauthorized without api key" do
    get "/api/v1/detection_config"
    expect(response).to have_http_status(:unauthorized)
  end
end
