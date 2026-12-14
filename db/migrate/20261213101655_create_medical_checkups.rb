class CreateMedicalCheckups < ActiveRecord::Migration[8.1]
  def change
    create_table :medical_checkups do |t|
      t.references :user, null: false, foreign_key: true
      t.date :checkup_date, null: false
      t.string :institution_name, null: false
      t.text :notes

      t.timestamps
    end

    add_index :medical_checkups, [ :user_id, :checkup_date ]
  end
end
