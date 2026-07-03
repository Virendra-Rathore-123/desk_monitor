class Employee < ApplicationRecord
  has_one_attached :photo

  validates :name, presence: true
  validates :employee_id, presence: true, uniqueness: true
  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :department, presence: true
end
