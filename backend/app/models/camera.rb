class Camera < ApplicationRecord
  STATUSES = %w[online offline].freeze

  enum :status, STATUSES.index_by(&:itself), default: "online"

  has_one_attached :video

  validates :name, presence: true
  validates :location, presence: true
  validates :rtsp_url, presence: true, unless: -> { video.attached? }
  validates :status, inclusion: { in: STATUSES }

  has_many :desks, dependent: :restrict_with_error
  has_many :detections, dependent: :destroy
end
