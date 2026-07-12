class CreateGarages < ActiveRecord::Migration[7.2]
  def change
    create_table :garages do |t|
      t.string :name, null: false
      t.string :address
      t.integer :capacity, null: false
      t.integer :ev_spots, null: false, default: 0

      t.timestamps
    end
  end
end
