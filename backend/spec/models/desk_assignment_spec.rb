require "rails_helper"

RSpec.describe DeskAssignment, type: :model do
  it "assigns an employee to a desk" do
    assignment = create(:desk_assignment)
    expect(assignment.active).to be true
  end

  it "allows only one active assignment per employee" do
    employee = create(:employee)
    desk1 = create(:desk)
    desk2 = create(:desk)
    create(:desk_assignment, employee: employee, desk: desk1, active: true)

    duplicate = build(:desk_assignment, employee: employee, desk: desk2, active: true)
    expect(duplicate).not_to be_valid
    expect(duplicate.errors[:employee_id]).to be_present
  end
end
