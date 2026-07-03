class DeskAssignment < ApplicationRecord
  belongs_to :employee
  belongs_to :desk

  scope :active, -> { where(active: true) }

  validates :employee_id, uniqueness: { conditions: -> { where(active: true) }, message: "already has an active desk assignment" }, if: :active?

  private

  def active?
    active
  end
end
