module Detections
  class ProcessService
    def self.call(**params)
      new(**params).call
    end

    def initialize(employee_id:, camera_id:, desk_id:, status:, confidence:, detected_at:)
      @employee_id = employee_id
      @camera_id = camera_id
      @desk_id = desk_id
      @status = status
      @confidence = confidence
      @detected_at = detected_at
    end

    def call
      employee = Employee.find(employee_id)
      detection = Detection.create!(
        employee: employee,
        camera_id: camera_id,
        desk_id: desk_id,
        status: status,
        confidence: confidence,
        detected_at: detected_at
      )

      employee_attrs = { attendance_status: status }
      if status == "present"
        employee_attrs[:last_seen_at] = detected_at
        employee.notifications.unread.where(notification_type: "attendance").update_all(read_at: Time.current)
      end
      employee.update!(employee_attrs)

      if status == "away"
        last_seen = employee.last_seen_at
        away_duration = last_seen ? (Time.current - last_seen) : 999999
        threshold_seconds = ENV.fetch("AWAY_THRESHOLD_SECONDS", "1").to_i

        if away_duration >= threshold_seconds
          unless Notification.unread.exists?(employee_id: employee.id, notification_type: "attendance")
            Notification.create!(
              employee: employee,
              message: "#{employee.name} has been away for more than #{threshold_seconds} seconds.",
              notification_type: "attendance"
            )
          end
        end
      end

      DashboardChannel.broadcast_update
      ServiceResult::Result.success(record: detection)
    rescue ActiveRecord::RecordNotFound, ActiveRecord::RecordInvalid => e
      ServiceResult::Result.failure(errors: [e.message])
    end

    private

    attr_reader :employee_id, :camera_id, :desk_id, :status, :confidence, :detected_at
  end
end
