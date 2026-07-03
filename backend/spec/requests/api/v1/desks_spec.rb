require "rails_helper"

RSpec.describe "Api::V1::Desks", type: :request do
  let!(:admin) { create(:admin) }
  let(:headers) { login_headers(admin) }

  describe "GET /api/v1/desks" do
    it "returns all desks" do
      create_list(:desk, 2)
      get "/api/v1/desks", headers: headers
      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)["desks"].size).to eq(2)
    end
  end

  describe "POST /api/v1/desks" do
    it "creates a desk" do
      camera = create(:camera)
      params = {
        desk: {
          desk_name: "Desk A1",
          camera_id: camera.id,
          polygon_coordinates: [{ x: 0, y: 0 }, { x: 50, y: 0 }, { x: 50, y: 50 }],
          status: "active"
        }
      }
      expect { post "/api/v1/desks", params: params, headers: headers }.to change(Desk, :count).by(1)
      expect(response).to have_http_status(:created)
    end
  end
end
