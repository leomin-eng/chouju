class CreateCheckupResults < ActiveRecord::Migration[8.1]
  def change
    create_table :checkup_results do |t|
      t.references :medical_checkup, null: false, foreign_key: true
      t.string :item_name, null: false
      t.decimal :value, precision: 10, scale: 2, null: false
      t.string :unit
      t.string :judgement

      t.timestamps
    end

    add_index :checkup_results, [ :medical_checkup_id, :item_name ]
  end
end
