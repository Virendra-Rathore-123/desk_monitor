require "rails_helper"

RSpec.describe Attendance::CheckAwayJob, type: :job do
  include ActiveJob::TestHelper

  it "creates notification when employee is away too long" do
    employee = create(:employee, attendance_status: "away", last_seen_at: 10.minutes.ago, name: "John")

    expect {
      described_class.perform_now
    }.to change(Notification, :count).by(1)

    expect(Notification.last.message).to include("John")
    expect(Notification.last.message).to include("5 minutes")
  end

  it "does not notify present employees" do
    create(:employee, attendance_status: "present", last_seen_at: 10.minutes.ago)

    expect { described_class.perform_now }.not_to change(Notification, :count)
  end
end
