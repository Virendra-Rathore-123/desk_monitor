module Api
  module V1
    class EmployeesController < BaseController
      before_action :set_employee, only: [:show, :update, :destroy]

      def index
        authorize Employee
        employees = policy_scope(Employee).order(:name)
        render json: { employees: employees.map { |e| employee_json(e) } }
      end

      def show
        authorize @employee
        render json: { employee: employee_json(@employee) }
      end

      def create
        employee = Employee.new(employee_params)
        authorize employee

        if employee.save
          attach_photo(employee)
          render json: { employee: employee_json(employee) }, status: :created
        else
          render json: { errors: employee.errors.full_messages }, status: :unprocessable_content
        end
      end

      def update
        authorize @employee

        if @employee.update(employee_params)
          attach_photo(@employee)
          render json: { employee: employee_json(@employee) }
        else
          render json: { errors: @employee.errors.full_messages }, status: :unprocessable_content
        end
      end

      def destroy
        authorize @employee
        @employee.destroy!
        render json: { message: "Employee deleted successfully" }
      end

      private

      def set_employee
        @employee = Employee.find(params[:id])
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Employee not found" }, status: :not_found
      end

      def employee_params
        params.require(:employee).permit(:name, :employee_id, :email, :department, :photo)
      end

      def attach_photo(employee)
        return unless params.dig(:employee, :photo).present?

        employee.photo.attach(params[:employee][:photo])
      end

      def employee_json(employee)
        {
          id: employee.id,
          name: employee.name,
          employee_id: employee.employee_id,
          email: employee.email,
          department: employee.department,
          photo_url: photo_url(employee)
        }
      end

      def photo_url(employee)
        return nil unless employee.photo.attached?

        Rails.application.routes.url_helpers.rails_blob_url(employee.photo, only_path: false)
      end
    end
  end
end
