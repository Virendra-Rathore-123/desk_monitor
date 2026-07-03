require "rails_helper"

RSpec.describe "Api::V1::DeskAssignments", type: :request do
  let!(:admin) { create(:admin) }
  let(:headers) { login_headers(admin) }

  it "assigns employee to desk" do
    employee = create(:employee)
    desk = create(:desk)

    post "/api/v1/desk_assignments",
         params: { desk_assignment: { employee_id: employee.id, desk_id: desk.id } },
         headers: headers

    expect(response).to have_http_status(:created)
    json = JSON.parse(response.body)
    expect(json["desk_assignment"]["employee_id"]).to eq(employee.id)
    expect(json["desk_assignment"]["desk_id"]).to eq(desk.id)
  end
end
