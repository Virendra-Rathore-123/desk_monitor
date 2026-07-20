require "rails_helper"

RSpec.describe DeskAssignments::AssignService do
  describe ".call" do
    it "creates an active assignment" do
      employee = create(:employee)
      desk = create(:desk)

      result = described_class.call(employee: employee, desk: desk)

      expect(result.success?).to be true
      expect(employee.active_desk_assignment.desk).to eq(desk)
    end

    it "deactivates previous assignment when reassigning" do
      employee = create(:employee)
      old_desk = create(:desk)
      new_desk = create(:desk)
      create(:desk_assignment, employee: employee, desk: old_desk, active: true)

      result = described_class.call(employee: employee, desk: new_desk)

      expect(result.success?).to be true
      expect(employee.active_desk_assignment.desk).to eq(new_desk)
      expect(old_desk.desk_assignments.active.count).to eq(0)
    end

    it "deactivates previous assignment on the same desk when another employee is assigned" do
      desk = create(:desk)
      old_employee = create(:employee)
      new_employee = create(:employee)
      create(:desk_assignment, employee: old_employee, desk: desk, active: true)

      result = described_class.call(employee: new_employee, desk: desk)

      expect(result.success?).to be true
      expect(new_employee.active_desk_assignment.desk).to eq(desk)
      expect(old_employee.active_desk_assignment).to be_nil
    end
  end
end
