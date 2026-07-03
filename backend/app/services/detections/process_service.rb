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

      employee.update!(
        attendance_status: status,
        last_seen_at: detected_at
      )

      DashboardChannel.broadcast_update
      ServiceResult::Result.success(record: detection)
    rescue ActiveRecord::RecordNotFound, ActiveRecord::RecordInvalid => e
      ServiceResult::Result.failure(errors: [e.message])
    end

    private

    attr_reader :employee_id, :camera_id, :desk_id, :status, :confidence, :detected_at
  end
end
