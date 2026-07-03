require "rails_helper"

RSpec.describe Detections::ProcessService do
  describe ".call" do
    let(:employee) { create(:employee, attendance_status: "away") }
    let(:camera) { create(:camera) }
    let(:desk) { create(:desk, camera: camera) }

    it "stores detection and updates employee status" do
      result = described_class.call(
        employee_id: employee.id,
        camera_id: camera.id,
        desk_id: desk.id,
        status: "present",
        confidence: 0.95,
        detected_at: Time.current
      )

      expect(result.success?).to be true
      expect(Detection.count).to eq(1)
      employee.reload
      expect(employee.attendance_status).to eq("present")
      expect(employee.last_seen_at).to be_present
    end
  end
end
