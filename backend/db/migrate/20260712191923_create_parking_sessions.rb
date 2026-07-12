class CreateParkingSessions < ActiveRecord::Migration[7.2]
  def change
    create_table :parking_sessions do |t|
      t.references :garage, null: false, foreign_key: true
      t.references :vehicle, null: false, foreign_key: true
      t.datetime :entered_at, null: false
      t.datetime :exited_at
      t.integer :status, null: false, default: 0
      t.integer :amount_cents

      t.timestamps
    end
    # La query más frecuente del sistema es "sesiones activas de un garage"
    # (ocupación en vivo): índice compuesto a la medida.
    add_index :parking_sessions, [ :garage_id, :status ]
  end
end
