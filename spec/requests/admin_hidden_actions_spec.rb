require "rails_helper"

RSpec.describe "管理画面の削除ボタンの出し分け", type: :request do
  let(:delete_button) { %r{<button[^>]*>\s*削除\s*</button>} }

  def detail_paths(owner)
    [
      admin_medical_checkup_path(create(:medical_checkup, user: owner)),
      admin_health_record_path(create(:health_record, user: owner)),
      admin_appointment_path(create(:appointment, user: owner))
    ]
  end

  it "通常の管理者には削除ボタンが表示される" do
    sign_in create(:user, admin: true)
    detail_paths(create(:user)).each do |path|
      get path
      expect(response).to have_http_status(:ok)
      expect(response.body).to match(delete_button)
    end
  end

  it "ゲスト管理者には削除ボタンを出さず、閲覧のみと案内する" do
    guest_admin = User.create_guest_admin!
    sign_in guest_admin
    detail_paths(guest_admin).each do |path|
      get path
      expect(response).to have_http_status(:ok)
      expect(response.body).not_to match(delete_button)
      expect(response.body).to include("閲覧のみ")
    end
  end
end
