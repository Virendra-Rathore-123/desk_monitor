class AddAttendanceToEmployees < ActiveRecord::Migration[7.1]
  def change
    add_column :employees, :attendance_status, :string, null: false, default: "away"
    add_column :employees, :last_seen_at, :datetime
  end
end
