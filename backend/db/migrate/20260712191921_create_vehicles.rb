class CreateVehicles < ActiveRecord::Migration[7.2]
  def change
    create_table :vehicles do |t|
      t.string :license_plate, null: false
      t.boolean :ev, null: false, default: false

      t.timestamps
    end
    # La validación uniqueness del modelo NO basta: este índice único es la
    # garantía real contra placas duplicadas bajo requests concurrentes.
    add_index :vehicles, :license_plate, unique: true
  end
end
