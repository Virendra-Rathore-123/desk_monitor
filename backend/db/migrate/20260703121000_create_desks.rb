class CreateDesks < ActiveRecord::Migration[7.1]
  def change
    create_table :desks do |t|
      t.string :desk_name, null: false
      t.references :camera, null: false, foreign_key: true
      t.jsonb :polygon_coordinates, null: false, default: []
      t.string :status, null: false, default: "active"

      t.timestamps
    end
  end
end
