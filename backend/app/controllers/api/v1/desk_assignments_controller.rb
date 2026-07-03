module Api
  module V1
    class DeskAssignmentsController < BaseController
      def create
        authorize DeskAssignment
        employee = Employee.find(params.dig(:desk_assignment, :employee_id))
        desk = Desk.find(params.dig(:desk_assignment, :desk_id))

        result = DeskAssignments::AssignService.call(employee: employee, desk: desk)

        if result.success?
          render json: { desk_assignment: assignment_json(result.record) }, status: :created
        else
          render json: { errors: result.errors }, status: :unprocessable_content
        end
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Employee or desk not found" }, status: :not_found
      end

      def index
        authorize DeskAssignment
        assignments = DeskAssignment.active.includes(:employee, :desk)
        render json: { desk_assignments: assignments.map { |a| assignment_json(a) } }
      end

      def destroy
        assignment = DeskAssignment.active.find(params[:id])
        authorize assignment
        assignment.update!(active: false)
        render json: { message: "Assignment removed successfully" }
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Assignment not found" }, status: :not_found
      end

      private

      def assignment_json(assignment)
        {
          id: assignment.id,
          employee_id: assignment.employee_id,
          employee_name: assignment.employee.name,
          desk_id: assignment.desk_id,
          desk_name: assignment.desk.desk_name,
          active: assignment.active
        }
      end
    end
  end
end
