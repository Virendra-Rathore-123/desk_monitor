class Desk < ApplicationRecord
  STATUSES = %w[active inactive].freeze

  enum :status, STATUSES.index_by(&:itself), default: "active"

  belongs_to :camera
  has_many :desk_assignments, dependent: :destroy
  has_many :employees, through: :desk_assignments

  validates :desk_name, presence: true
  validates :polygon_coordinates, presence: true
  validates :status, inclusion: { in: STATUSES }
end
