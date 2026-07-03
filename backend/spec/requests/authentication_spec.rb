require "rails_helper"

RSpec.describe "Authentication", type: :request do
  describe "POST /api/v1/auth/login" do
    let!(:admin) { create(:admin, email: "admin@example.com", password: "password123") }

    context "with valid credentials" do
      it "returns a JWT token and admin details" do
        post "/api/v1/auth/login", params: { admin: { email: "admin@example.com", password: "password123" } }

        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)
        expect(json["token"]).to be_present
        expect(json["admin"]["email"]).to eq("admin@example.com")
        expect(response.headers["Authorization"]).to be_present
      end
    end

    context "with invalid credentials" do
      it "returns unauthorized" do
        post "/api/v1/auth/login", params: { admin: { email: "admin@example.com", password: "wrong" } }

        expect(response).to have_http_status(:unauthorized)
        json = JSON.parse(response.body)
        expect(json["error"]).to be_present
      end
    end
  end

  describe "DELETE /api/v1/auth/logout" do
    let!(:admin) { create(:admin, email: "logout@example.com", password: "password123") }

    it "returns success when authenticated" do
      delete "/api/v1/auth/logout", headers: login_headers(admin)

      expect(response).to have_http_status(:ok)
    end

    it "returns unauthorized when not authenticated" do
      delete "/api/v1/auth/logout"

      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "GET /api/v1/auth/me" do
    let!(:admin) { create(:admin, email: "admin@example.com") }

    it "returns current admin when authenticated" do
      get "/api/v1/auth/me", headers: login_headers(admin)

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["admin"]["email"]).to eq("admin@example.com")
    end

    it "returns unauthorized when not authenticated" do
      get "/api/v1/auth/me"

      expect(response).to have_http_status(:unauthorized)
    end
  end
end
