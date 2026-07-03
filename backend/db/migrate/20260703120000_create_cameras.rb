class CreateCameras < ActiveRecord::Migration[7.1]
  def change
    create_table :cameras do |t|
      t.string :name, null: false
      t.string :location, null: false
      t.string :rtsp_url, null: false
      t.string :status, null: false, default: "online"

      t.timestamps
    end
  end
end
