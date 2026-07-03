module Attendance
  class CheckAwayJob < ApplicationJob
    queue_as :default

    def perform
      threshold = Attendance.away_threshold_minutes.minutes.ago

      Employee.where(attendance_status: "away")
              .where("last_seen_at < ? OR last_seen_at IS NULL", threshold)
              .find_each do |employee|
        next if Notification.unread.exists?(employee_id: employee.id, notification_type: "attendance")

        Notification.create!(
          employee: employee,
          message: "#{employee.name} has been away for more than #{Attendance.away_threshold_minutes} minutes.",
          notification_type: "attendance"
        )
        DashboardChannel.broadcast_update
      end
    end
  end
end
