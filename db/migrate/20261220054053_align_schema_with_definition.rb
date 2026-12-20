# 定義書(テーブル定義書)に合わせて、型・精度・長さ・必須を整える。
# 既存データを消さない(広げる変更と、空欄の補完のみ)。検査値だけ精度が狭まるが、
# 超過する値があればPostgreSQLがエラーにして全体をロールバックするため、黙って丸められることはない。
class AlignSchemaWithDefinition < ActiveRecord::Migration[8.1]
  def up
    change_column :health_records, :height, :decimal, precision: 5, scale: 1
    change_column :health_records, :weight, :decimal, precision: 5, scale: 1
    change_column :health_records, :sleep_hours, :decimal, precision: 4, scale: 1
    change_column :checkup_results, :value, :decimal, precision: 8, scale: 2, null: false
    change_column :checkup_results, :item_name, :string, limit: 255, null: false
    change_column :checkup_results, :unit, :string, limit: 255
    change_column :checkup_results, :judgement, :string, limit: 255
    change_column :medical_checkups, :institution_name, :string, limit: 255, null: false

    rename_column :appointments, :facility_name, :institution_name
    rename_column :appointments, :note, :notes
    execute "UPDATE appointments SET institution_name = '未入力' WHERE institution_name IS NULL OR institution_name = ''"
    change_column :appointments, :title, :string, limit: 255, null: false
    change_column :appointments, :institution_name, :string, limit: 255, null: false
  end

  def down
    raise ActiveRecord::IrreversibleMigration
  end
end
