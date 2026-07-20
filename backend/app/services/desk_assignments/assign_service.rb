module DeskAssignments
  class AssignService
    def self.call(employee:, desk:)
      new(employee: employee, desk: desk).call
    end

    def initialize(employee:, desk:)
      @employee = employee
      @desk = desk
    end

    def call
      assignment = nil

      ActiveRecord::Base.transaction do
        employee.desk_assignments.active.update_all(active: false, updated_at: Time.current)
        desk.desk_assignments.active.update_all(active: false, updated_at: Time.current)
        assignment = employee.desk_assignments.create!(desk: desk, active: true)
      end

      ServiceResult::Result.success(record: assignment)
    rescue ActiveRecord::RecordInvalid => e
      ServiceResult::Result.failure(errors: e.record.errors.full_messages)
    end

    private

    attr_reader :employee, :desk
  end
end
