class Detection < ApplicationRecord
  STATUSES = %w[present away].freeze

  belongs_to :employee
  belongs_to :camera
  belongs_to :desk

  validates :status, inclusion: { in: STATUSES }
  validates :confidence, presence: true, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 1 }
  validates :detected_at, presence: true
end
