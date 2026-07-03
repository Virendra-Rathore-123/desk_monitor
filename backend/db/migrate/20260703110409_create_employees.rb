class CreateEmployees < ActiveRecord::Migration[7.1]
  def change
    create_table :employees do |t|
      t.string :name
      t.string :employee_id
      t.string :email
      t.string :department

      t.timestamps
    end
    add_index :employees, :employee_id, unique: true
    add_index :employees, :email, unique: true
  end
end
