module Api
  module V1
    class BaseController < ApplicationController
      before_action :authenticate_admin!

      private

      def pundit_user
        current_admin
      end
    end
  end
end
