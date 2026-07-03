module Notifications
  class CreateService
    def self.call(message:, notification_type:, employee: nil)
      Notification.create!(
        message: message,
        notification_type: notification_type,
        employee: employee
      )
    end
  end
end
