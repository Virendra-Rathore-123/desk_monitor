module Api
  module V1
    class CameraSnapshotsController < BaseController
      def show
        camera = Camera.find(params[:camera_id])
        authorize camera

        rtsp_url = camera.video.attached? ? ActiveStorage::Blob.service.path_for(camera.video.key) : camera.rtsp_url
        body, content_type = Cameras::SnapshotService.call(rtsp_url: rtsp_url)
        send_data body, type: content_type, disposition: "inline"
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Camera not found" }, status: :not_found
      rescue Cameras::SnapshotService::Unavailable => e
        render json: { error: e.message }, status: :service_unavailable
      end
    end
  end
end
