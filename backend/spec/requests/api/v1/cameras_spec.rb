require "rails_helper"

RSpec.describe "Api::V1::Cameras", type: :request do
  let!(:admin) { create(:admin) }
  let(:headers) { login_headers(admin) }

  describe "GET /api/v1/cameras" do
    it "returns all cameras when authenticated" do
      create_list(:camera, 2)

      get "/api/v1/cameras", headers: headers

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["cameras"].size).to eq(2)
    end

    it "returns unauthorized when not authenticated" do
      get "/api/v1/cameras"
      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "POST /api/v1/cameras" do
    let(:valid_params) do
      {
        camera: {
          name: "Lobby Cam",
          location: "Lobby",
          rtsp_url: "rtsp://10.0.0.1/live",
          status: "online"
        }
      }
    end

    it "creates a camera when authenticated" do
      expect {
        post "/api/v1/cameras", params: valid_params, headers: headers
      }.to change(Camera, :count).by(1)

      expect(response).to have_http_status(:created)
      json = JSON.parse(response.body)
      expect(json["camera"]["name"]).to eq("Lobby Cam")
    end

    it "returns errors for invalid params" do
      post "/api/v1/cameras", params: { camera: { name: "" } }, headers: headers

      expect(response).to have_http_status(:unprocessable_content)
      json = JSON.parse(response.body)
      expect(json["errors"]).to be_present
    end
  end

  describe "PATCH /api/v1/cameras/:id" do
    let!(:camera) { create(:camera, name: "Old Name") }

    it "updates the camera" do
      patch "/api/v1/cameras/#{camera.id}",
            params: { camera: { name: "New Name" } },
            headers: headers

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)["camera"]["name"]).to eq("New Name")
    end
  end

  describe "DELETE /api/v1/cameras/:id" do
    let!(:camera) { create(:camera) }

    it "deletes the camera" do
      expect {
        delete "/api/v1/cameras/#{camera.id}", headers: headers
      }.to change(Camera, :count).by(-1)

      expect(response).to have_http_status(:ok)
    end
  end
end
