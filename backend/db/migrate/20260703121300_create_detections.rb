class CreateDetections < ActiveRecord::Migration[7.1]
  def change
    create_table :detections do |t|
      t.references :employee, null: false, foreign_key: true
      t.references :camera, null: false, foreign_key: true
      t.references :desk, null: false, foreign_key: true
      t.string :status, null: false
      t.decimal :confidence, precision: 5, scale: 4, null: false
      t.datetime :detected_at, null: false

      t.timestamps
    end
  end
end
