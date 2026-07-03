require "rails_helper"

RSpec.describe Employee, type: :model do
  describe "validations" do
    it "is valid with required attributes" do
      employee = build(:employee)
      expect(employee).to be_valid
    end

    it "requires name" do
      employee = build(:employee, name: nil)
      expect(employee).not_to be_valid
      expect(employee.errors[:name]).to be_present
    end

    it "requires employee_id" do
      employee = build(:employee, employee_id: nil)
      expect(employee).not_to be_valid
      expect(employee.errors[:employee_id]).to be_present
    end

    it "requires unique employee_id" do
      create(:employee, employee_id: "EMP001")
      duplicate = build(:employee, employee_id: "EMP001")
      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:employee_id]).to be_present
    end

    it "requires email" do
      employee = build(:employee, email: nil)
      expect(employee).not_to be_valid
      expect(employee.errors[:email]).to be_present
    end

    it "requires unique email" do
      create(:employee, email: "john@example.com")
      duplicate = build(:employee, email: "john@example.com")
      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:email]).to be_present
    end

    it "requires department" do
      employee = build(:employee, department: nil)
      expect(employee).not_to be_valid
      expect(employee.errors[:department]).to be_present
    end
  end

  describe "photo" do
    it "can attach a photo" do
      employee = create(:employee)
      employee.photo.attach(
        io: File.open(Rails.root.join("spec/fixtures/files/sample.jpg")),
        filename: "sample.jpg",
        content_type: "image/jpeg"
      )
      expect(employee.photo).to be_attached
    end
  end
end
