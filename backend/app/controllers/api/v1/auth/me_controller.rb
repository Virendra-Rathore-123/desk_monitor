module Api
  module V1
    module Auth
      class MeController < ApplicationController
        before_action :authenticate_admin!

        def show
          render json: {
            admin: { id: current_admin.id, email: current_admin.email }
          }, status: :ok
        end
      end
    end
  end
end
