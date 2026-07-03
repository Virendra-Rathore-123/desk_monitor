module Api
  module V1
    class NotificationsController < BaseController
      def index
        notifications = Notification.recent.limit(20)
        render json: { notifications: notifications.map { |n| notification_json(n) } }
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
