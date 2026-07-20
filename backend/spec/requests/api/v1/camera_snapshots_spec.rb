require "rails_helper"

RSpec.describe "Api::V1::CameraSnapshots", type: :request do
  let(:admin) { create(:admin) }
  let(:headers) { login_headers(admin) }
  let(:camera) { create(:camera) }
  let(:jpeg) { "\xFF\xD8\xFFfakejpeg" }

  describe "GET /api/v1/cameras/:camera_id/snapshot" do
    it "returns jpeg snapshot from detection service" do
      allow(Cameras::SnapshotService).to receive(:call)
        .with(rtsp_url: camera.rtsp_url)
        .and_return([jpeg, "image/jpeg"])

      get "/api/v1/cameras/#{camera.id}/snapshot", headers: headers

      expect(response).to have_http_status(:ok)
      expect(response.content_type).to include("image/jpeg")
      expect(response.body).to eq(jpeg)
    end

    it "returns service unavailable when detection service is down" do
      allow(Cameras::SnapshotService).to receive(:call)
        .and_raise(Cameras::SnapshotService::Unavailable, "Detection service unavailable")

      get "/api/v1/cameras/#{camera.id}/snapshot", headers: headers

      expect(response).to have_http_status(:service_unavailable)
      expect(JSON.parse(response.body)["error"]).to include("Detection service unavailable")
    end

    it "requires authentication" do
      get "/api/v1/cameras/#{camera.id}/snapshot"

      expect(response).to have_http_status(:unauthorized)
    end
  end
end
