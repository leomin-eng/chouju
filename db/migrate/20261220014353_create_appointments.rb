class CreateAppointments < ActiveRecord::Migration[8.1]
  def change
    create_table :appointments do |t|
      t.references :user, null: false, foreign_key: true
      t.string :title, null: false, limit: 100
      t.datetime :scheduled_at, null: false
      t.string :facility_name, limit: 100
      t.integer :status, null: false, default: 0
      t.text :note

      t.timestamps
    end

    add_index :appointments, [ :user_id, :scheduled_at ]
    add_check_constraint :appointments, "status IN (0, 1, 2)", name: "appointments_status_range"
  end
end
