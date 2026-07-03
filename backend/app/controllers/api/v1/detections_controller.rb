module Api
  module V1
    class DetectionsController < ApplicationController
      include DetectionApiAuthenticatable

      def create
        result = Detections::ProcessService.call(
          employee_id: detection_params[:employee_id],
          camera_id: detection_params[:camera_id],
          desk_id: detection_params[:desk_id],
          status: detection_params[:status],
          confidence: detection_params[:confidence],
          detected_at: detection_params[:detected_at]
        )

        if result.success?
          render json: { detection: detection_json(result.record) }, status: :created
        else
          render json: { errors: result.errors }, status: :unprocessable_content
        end
      end

      private

      def detection_params
        params.permit(:employee_id, :camera_id, :desk_id, :status, :confidence, :detected_at)
      end

      def detection_json(detection)
        {
          id: detection.id,
          employee_id: detection.employee_id,
          camera_id: detection.camera_id,
          desk_id: detection.desk_id,
          status: detection.status,
          confidence: detection.confidence.to_f,
          detected_at: detection.detected_at.iso8601
        }
      end
    end
  end
end
