module Api
  module V1
    class DesksController < BaseController
      before_action :set_desk, only: [:show, :update, :destroy]

      def index
        authorize Desk
        desks = policy_scope(Desk).order(:desk_name)
        render json: { desks: desks.map { |d| desk_json(d) } }
      end

      def show
        authorize @desk
        render json: { desk: desk_json(@desk) }
      end

      def create
        desk = Desk.new(desk_params)
        authorize desk

        if desk.save
          render json: { desk: desk_json(desk) }, status: :created
        else
          render json: { errors: desk.errors.full_messages }, status: :unprocessable_content
        end
      end

      def update
        authorize @desk

        if @desk.update(desk_params)
          render json: { desk: desk_json(@desk) }
        else
          render json: { errors: @desk.errors.full_messages }, status: :unprocessable_content
        end
      end

      def destroy
        authorize @desk
        @desk.destroy!
        render json: { message: "Desk deleted successfully" }
      end

      private

      def set_desk
        @desk = Desk.find(params[:id])
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Desk not found" }, status: :not_found
      end

      def desk_params
        params.require(:desk).permit(:desk_name, :camera_id, :status, polygon_coordinates: [:x, :y])
      end

      def desk_json(desk)
        {
          id: desk.id,
          desk_name: desk.desk_name,
          camera_id: desk.camera_id,
          camera_name: desk.camera.name,
          polygon_coordinates: desk.polygon_coordinates,
          status: desk.status
        }
      end
    end
  end
end
