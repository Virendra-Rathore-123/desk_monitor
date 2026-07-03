module Api
  module V1
    module Auth
      class SessionsController < Devise::SessionsController
        respond_to :json

        skip_before_action :verify_signed_out_user, only: :destroy

        def destroy
          unless current_admin
            render json: { error: "Unauthorized" }, status: :unauthorized
            return
          end

          sign_out(current_admin)
          render json: { message: "Logged out successfully" }, status: :ok
        end

        private

        def respond_with(resource, _opts = {})
          render json: {
            token: request.env["warden-jwt_auth.token"],
            admin: { id: resource.id, email: resource.email }
          }, status: :ok
        end
      end
    end
  end
end
