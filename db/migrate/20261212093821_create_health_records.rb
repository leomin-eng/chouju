class CreateHealthRecords < ActiveRecord::Migration[8.1]
  def change
    create_table :health_records do |t|
      t.references :user, null: false, foreign_key: true
      t.decimal :height, precision: 4, scale: 1
      t.decimal :weight, precision: 4, scale: 1
      t.decimal :body_fat_percentage, precision: 4, scale: 1
      t.integer :blood_pressure_systolic
      t.integer :blood_pressure_diastolic
      t.decimal :sleep_hours, precision: 3, scale: 1
      t.datetime :recorded_at, null: false

      t.timestamps
    end

    add_index :health_records, [ :user_id, :recorded_at ]

    add_check_constraint :health_records, "height IS NULL OR height BETWEEN 50 AND 250", name: "health_records_height_range"
    add_check_constraint :health_records, "weight IS NULL OR weight BETWEEN 10 AND 300", name: "health_records_weight_range"
    add_check_constraint :health_records, "body_fat_percentage IS NULL OR body_fat_percentage BETWEEN 1 AND 70", name: "health_records_body_fat_range"
    add_check_constraint :health_records, "blood_pressure_systolic IS NULL OR blood_pressure_systolic BETWEEN 50 AND 250", name: "health_records_systolic_range"
    add_check_constraint :health_records, "blood_pressure_diastolic IS NULL OR blood_pressure_diastolic BETWEEN 30 AND 150", name: "health_records_diastolic_range"
    add_check_constraint :health_records, "sleep_hours IS NULL OR sleep_hours BETWEEN 0 AND 24", name: "health_records_sleep_range"
  end
end
