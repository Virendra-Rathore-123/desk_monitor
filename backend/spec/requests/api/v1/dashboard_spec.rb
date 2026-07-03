require "rails_helper"

RSpec.describe "Api::V1::Dashboard", type: :request do
  let!(:admin) { create(:admin) }
  let(:headers) { login_headers(admin) }

  it "returns dashboard stats" do
    create(:employee, attendance_status: "present")
    create(:employee, attendance_status: "away")
    create(:camera, status: "online")
    create(:notification, message: "Test notification")

    get "/api/v1/dashboard", headers: headers

    expect(response).to have_http_status(:ok)
    json = JSON.parse(response.body)
    expect(json["total_employees"]).to eq(2)
    expect(json["present_employees"]).to eq(1)
    expect(json["away_employees"]).to eq(1)
    expect(json["cameras"]).to eq(1)
    expect(json["recent_notifications"].size).to eq(1)
  end
end
