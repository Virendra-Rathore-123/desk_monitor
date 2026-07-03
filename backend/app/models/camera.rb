class Camera < ApplicationRecord
  STATUSES = %w[online offline].freeze

  enum :status, STATUSES.index_by(&:itself), default: "online"

  validates :name, presence: true
  validates :location, presence: true
  validates :rtsp_url, presence: true
  validates :status, inclusion: { in: STATUSES }

  has_many :desks, dependent: :restrict_with_error
  has_many :detections, dependent: :destroy
end
