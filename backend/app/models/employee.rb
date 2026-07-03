class Employee < ApplicationRecord
  ATTENDANCE_STATUSES = %w[present away].freeze

  has_one_attached :photo
  has_many :desk_assignments, dependent: :destroy
  has_one :active_desk_assignment, -> { active }, class_name: "DeskAssignment"
  has_one :desk, through: :active_desk_assignment
  has_many :detections, dependent: :destroy
  has_many :notifications, dependent: :nullify

  enum :attendance_status, ATTENDANCE_STATUSES.index_by(&:itself), default: "away"

  validates :name, presence: true
  validates :employee_id, presence: true, uniqueness: true
  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :department, presence: true
  validates :attendance_status, inclusion: { in: ATTENDANCE_STATUSES }
end
