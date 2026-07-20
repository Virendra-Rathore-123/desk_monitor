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

    it "does not update last_seen_at when status is away" do
      last_seen = 15.minutes.ago
      employee.update!(attendance_status: "present", last_seen_at: last_seen)

      described_class.call(
        employee_id: employee.id,
        camera_id: camera.id,
        desk_id: desk.id,
        status: "away",
        confidence: 1.0,
        detected_at: Time.current
      )

      employee.reload
      expect(employee.attendance_status).to eq("away")
      expect(employee.last_seen_at).to be_within(1.second).of(last_seen)
    end

    it "creates an away notification when employee goes away" do
      employee.update!(attendance_status: "present", last_seen_at: 10.seconds.ago)

      expect {
        described_class.call(
          employee_id: employee.id,
          camera_id: camera.id,
          desk_id: desk.id,
          status: "away",
          confidence: 1.0,
          detected_at: Time.current
        )
      }.to change(Notification, :count).by(1)

      notification = Notification.last
      expect(notification.employee).to eq(employee)
      expect(notification.notification_type).to eq("attendance")
      expect(notification.read_at).to be_nil
    end

    it "auto-reads unread attendance notifications when employee returns to desk" do
      create(:notification, employee: employee, notification_type: "attendance")

      described_class.call(
        employee_id: employee.id,
        camera_id: camera.id,
        desk_id: desk.id,
        status: "present",
        confidence: 0.95,
        detected_at: Time.current
      )

      expect(Notification.unread.count).to eq(0)
    end
  end
end
