class Notification < ApplicationRecord
  TYPES = %w[attendance camera].freeze

  belongs_to :employee, optional: true

  validates :message, presence: true
  validates :notification_type, inclusion: { in: TYPES }

  scope :recent, -> { order(created_at: :desc) }
  scope :unread, -> { where(read_at: nil) }
end
