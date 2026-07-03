module Api
  module V1
    class DashboardController < BaseController
      def show
        render json: {
          total_employees: Employee.count,
          present_employees: Employee.where(attendance_status: "present").count,
          away_employees: Employee.where(attendance_status: "away").count,
          cameras: Camera.count,
          recent_notifications: Notification.recent.limit(10).map { |n| notification_json(n) }
        }
      end

      private

      def notification_json(notification)
        {
          id: notification.id,
          message: notification.message,
          notification_type: notification.notification_type,
          created_at: notification.created_at.iso8601
        }
      end
    end
  end
end
