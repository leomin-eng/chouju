class AddGuestToUsers < ActiveRecord::Migration[8.1]
  OLD_GUESTS = "SELECT id FROM users WHERE email IN ('guest@example.com', 'guest_admin@example.com')".freeze

  def up
    add_column :users, :guest, :boolean, default: false, null: false
    add_column :users, :guest_token, :string
    add_index :users, :guest_token

    # 全員で共有していた旧ゲストと、そのデータを削除する(以後は、ログインごとに専用のゲストを作る)
    execute "DELETE FROM checkup_results WHERE medical_checkup_id IN (SELECT id FROM medical_checkups WHERE user_id IN (#{OLD_GUESTS}))"
    execute "DELETE FROM medical_checkups WHERE user_id IN (#{OLD_GUESTS})"
    execute "DELETE FROM health_records WHERE user_id IN (#{OLD_GUESTS})"
    execute "DELETE FROM appointments WHERE user_id IN (#{OLD_GUESTS})"
    execute "DELETE FROM users WHERE id IN (#{OLD_GUESTS})"
  end

  def down
    remove_index :users, :guest_token
    remove_column :users, :guest_token
    remove_column :users, :guest
  end
end
