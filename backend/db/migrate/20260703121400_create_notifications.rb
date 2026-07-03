class CreateNotifications < ActiveRecord::Migration[7.1]
  def change
    create_table :notifications do |t|
      t.references :employee, foreign_key: true
      t.string :message, null: false
      t.string :notification_type, null: false, default: "attendance"
      t.datetime :read_at

      t.timestamps
    end
  end
end
