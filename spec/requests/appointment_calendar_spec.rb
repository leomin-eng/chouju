require "rails_helper"

RSpec.describe "受診カレンダー", type: :request do
  let(:user) { create(:user) }
  let(:other_user) { create(:user, email: "other@example.com") }

  it "未ログインならログイン画面へ移動する" do
    get calendar_appointments_path
    expect(response).to redirect_to(new_user_session_path)
  end

  context "ログイン中" do
    before { sign_in user }

    it "指定した月の予定だけを表示し、月をまたぐ予定は別の月に出る" do
      create(:appointment, user: user, title: "年末の健診", scheduled_at: Time.zone.local(2026, 12, 31, 10, 0))
      create(:appointment, user: user, title: "年始の健診", scheduled_at: Time.zone.local(2027, 1, 5, 10, 0))

      get calendar_appointments_path(month: "2026-12")
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("2026年12月")
      expect(response.body).to include("年末の健診")
      expect(response.body).not_to include("年始の健診")

      get calendar_appointments_path(month: "2027-01")
      expect(response.body).to include("2027年1月")
      expect(response.body).to include("年始の健診")
      expect(response.body).not_to include("年末の健診")
    end

    it "他のユーザーの予定は表示されない" do
      create(:appointment, user: other_user, title: "他人の予定", scheduled_at: Time.zone.local(2026, 12, 10, 10, 0))
      get calendar_appointments_path(month: "2026-12")
      expect(response.body).not_to include("他人の予定")
    end

    it "月の指定が不正でも異常終了しない" do
      get calendar_appointments_path(month: "abc")
      expect(response).to have_http_status(:ok)
    end
  end
end
