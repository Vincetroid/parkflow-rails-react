class CreateRates < ActiveRecord::Migration[7.2]
  def change
    create_table :rates do |t|
      t.references :garage, null: false, foreign_key: true
      t.string :name, null: false
      # Dinero SIEMPRE en centavos (integer): los floats acumulan error binario.
      t.integer :hourly_cents, null: false
      t.integer :daily_max_cents # null = sin tope diario
      t.boolean :active, null: false, default: true

      t.timestamps
    end
    add_index :rates, [ :garage_id, :active ]
  end
end
