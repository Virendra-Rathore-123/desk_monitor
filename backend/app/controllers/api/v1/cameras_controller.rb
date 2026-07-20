module Api
  module V1
    class CamerasController < BaseController
      before_action :set_camera, only: [:show, :update, :destroy]

      def index
        authorize Camera
        cameras = policy_scope(Camera).order(:name)
        render json: { cameras: cameras.map { |c| camera_json(c) } }
      end

      def show
        authorize @camera
        render json: { camera: camera_json(@camera) }
      end

      def create
        camera = Camera.new(camera_params)
        authorize camera

        if camera.save
          render json: { camera: camera_json(camera) }, status: :created
        else
          render json: { errors: camera.errors.full_messages }, status: :unprocessable_content
        end
      end

      def update
        authorize @camera

        # If switching back to a live stream, purge the attached video
        if camera_params[:rtsp_url].present? && camera_params[:rtsp_url] != "file_upload"
          @camera.video.purge_later if @camera.video.attached?
        end

        if @camera.update(camera_params)
          render json: { camera: camera_json(@camera) }
        else
          render json: { errors: @camera.errors.full_messages }, status: :unprocessable_content
        end
      end

      def destroy
        authorize @camera
        @camera.destroy!
        render json: { message: "Camera deleted successfully" }
      end

      private

      def set_camera
        @camera = Camera.find(params[:id])
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Camera not found" }, status: :not_found
      end

      def camera_params
        params.require(:camera).permit(:name, :location, :rtsp_url, :status, :video)
      end

      def camera_json(camera)
        {
          id: camera.id,
          name: camera.name,
          location: camera.location,
          rtsp_url: camera.video.attached? ? "file_upload" : camera.rtsp_url,
          status: camera.status,
          video_filename: camera.video.attached? ? camera.video.filename.to_s : nil
        }
      end
    end
  end
end
