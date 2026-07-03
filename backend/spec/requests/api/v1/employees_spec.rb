require "rails_helper"

RSpec.describe "Api::V1::Employees", type: :request do
  let!(:admin) { create(:admin) }
  let(:headers) { login_headers(admin) }

  describe "GET /api/v1/employees" do
    it "returns all employees when authenticated" do
      create_list(:employee, 2)

      get "/api/v1/employees", headers: headers

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["employees"].size).to eq(2)
    end

    it "returns unauthorized when not authenticated" do
      get "/api/v1/employees"

      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "GET /api/v1/employees/:id" do
    let!(:employee) { create(:employee, name: "John Doe") }

    it "returns the employee when authenticated" do
      get "/api/v1/employees/#{employee.id}", headers: headers

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["employee"]["name"]).to eq("John Doe")
    end

    it "returns not found for missing employee" do
      get "/api/v1/employees/0", headers: headers

      expect(response).to have_http_status(:not_found)
    end
  end

  describe "POST /api/v1/employees" do
    let(:valid_params) do
      {
        employee: {
          name: "Jane Smith",
          employee_id: "EMP100",
          email: "jane@example.com",
          department: "HR"
        }
      }
    end

    it "creates an employee when authenticated" do
      expect {
        post "/api/v1/employees", params: valid_params, headers: headers
      }.to change(Employee, :count).by(1)

      expect(response).to have_http_status(:created)
      json = JSON.parse(response.body)
      expect(json["employee"]["name"]).to eq("Jane Smith")
    end

    it "returns errors for invalid params" do
      post "/api/v1/employees", params: { employee: { name: "" } }, headers: headers

      expect(response).to have_http_status(:unprocessable_content)
      json = JSON.parse(response.body)
      expect(json["errors"]).to be_present
    end

    it "returns unauthorized when not authenticated" do
      post "/api/v1/employees", params: valid_params

      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "PATCH /api/v1/employees/:id" do
    let!(:employee) { create(:employee, name: "John Doe") }

    it "updates the employee when authenticated" do
      patch "/api/v1/employees/#{employee.id}",
            params: { employee: { name: "John Updated" } },
            headers: headers

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["employee"]["name"]).to eq("John Updated")
    end
  end

  describe "DELETE /api/v1/employees/:id" do
    let!(:employee) { create(:employee) }

    it "deletes the employee when authenticated" do
      expect {
        delete "/api/v1/employees/#{employee.id}", headers: headers
      }.to change(Employee, :count).by(-1)

      expect(response).to have_http_status(:ok)
    end
  end
end
