module Api
  module V1
    class CameraHealthController < ApplicationController
      include DetectionApiAuthenticatable

      before_action :set_camera

      def update
        previous_status = @camera.status
        @camera.update!(status: health_params[:status])

        if previous_status == "online" && @camera.offline?
          Notifications::CreateService.call(
            message: "Camera #{@camera.id} is offline.",
            notification_type: "camera"
          )
          DashboardChannel.broadcast_update
        end

        render json: { camera: { id: @camera.id, status: @camera.status } }
      end

      private

      def set_camera
        @camera = Camera.find(params[:camera_id])
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Camera not found" }, status: :not_found
      end

      def health_params
        params.permit(:status)
      end
    end
  end
end
