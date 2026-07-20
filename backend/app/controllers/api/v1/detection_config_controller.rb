module Api
  module V1
    class DetectionConfigController < ApplicationController
      include DetectionApiAuthenticatable

      def show
        render json: {
          cameras: Camera.all.map { |c| camera_json(c) },
          desks: active_desks.map { |d| desk_json(d) },
          settings: {
            confidence_threshold: ENV.fetch("DETECTION_CONFIDENCE_THRESHOLD", "0.5").to_f,
            poll_interval_seconds: ENV.fetch("DETECTION_POLL_INTERVAL", "5").to_i
          }
        }
      end

      private

      def active_desks
        Desk.active.includes(:camera, desk_assignments: { employee: { photo_attachment: :blob } })
            .joins(:desk_assignments)
            .merge(DeskAssignment.active)
      end

      def camera_json(camera)
        {
          id: camera.id,
          name: camera.name,
          rtsp_url: camera.video.attached? ? ActiveStorage::Blob.service.path_for(camera.video.key) : camera.rtsp_url,
          status: camera.status
        }
      end

      def desk_json(desk)
        assignment = desk.desk_assignments.active.first
        employee = assignment&.employee

        {
          id: desk.id,
          desk_name: desk.desk_name,
          camera_id: desk.camera_id,
          polygon_coordinates: desk.polygon_coordinates,
          employee: employee && {
            id: employee.id,
            name: employee.name,
            employee_id: employee.employee_id,
            photo_url: employee_photo_url(employee)
          }
        }
      end

      def employee_photo_url(employee)
        return nil unless employee.photo.attached?

        Rails.application.routes.url_helpers.rails_blob_url(employee.photo, only_path: false)
      end
    end
  end
end
