module DetectionApiAuthenticatable
  extend ActiveSupport::Concern

  included do
    before_action :authenticate_detection_api!
  end

  private

  def authenticate_detection_api!
    expected = Rails.application.credentials.detection_api_key.presence ||
               ENV.fetch("DETECTION_API_KEY", "dev-detection-key")
    provided = request.headers["X-Detection-Api-Key"].to_s

    return if provided.present? && ActiveSupport::SecurityUtils.secure_compare(provided, expected)

    render json: { error: "Unauthorized" }, status: :unauthorized
  end
end
