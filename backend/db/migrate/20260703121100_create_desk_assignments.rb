class CreateDeskAssignments < ActiveRecord::Migration[7.1]
  def change
    create_table :desk_assignments do |t|
      t.references :employee, null: false, foreign_key: true
      t.references :desk, null: false, foreign_key: true
      t.boolean :active, null: false, default: true

      t.timestamps
    end

    add_index :desk_assignments, :employee_id, unique: true, where: "active = true", name: "index_active_desk_assignments_on_employee_id"
  end
end
