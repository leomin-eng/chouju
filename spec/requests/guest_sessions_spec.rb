require "rails_helper"

RSpec.describe "ゲストログイン", type: :request do
  describe "一般ユーザーのゲストログイン" do
    it "専用のゲストとデモデータが作られ、健康記録へ移動する" do
      expect { post guest_sign_in_path }.to change(User.guests, :count).by(1)
      expect(response).to redirect_to(health_records_path)

      guest = User.guests.last
      expect(guest).not_to be_admin
      expect(guest.health_records.count).to eq 3
      expect(guest.medical_checkups.count).to eq 2
      expect(CheckupResult.where(medical_checkup: guest.medical_checkups).count).to eq 3
      expect(guest.appointments.count).to eq 1
    end

    it "ログインのたびに、別々のゲストが作られる" do
      post guest_sign_in_path
      first_token = User.guests.last.guest_token
      post guest_sign_in_path

      expect(User.guests.count).to eq 2
      expect(User.guests.pluck(:guest_token)).not_to include(nil)
      expect(User.guests.last.guest_token).not_to eq first_token
    end

    it "別のゲストのデータは、一覧に出ない" do
      other = User.create_guest!
      sign_in User.create_guest!

      get health_records_path
      expect(response.body).not_to include(%(href="/health_records/#{other.health_records.first.id}"))
    end

    it "別のゲストのデータの詳細は、見られない" do
      other = User.create_guest!
      sign_in User.create_guest!

      get health_record_path(other.health_records.first)
      expect(response).to have_http_status(:not_found)
    end

    it "ログアウトすると、そのゲストのデータが削除される" do
      post guest_sign_in_path
      guest = User.guests.last

      expect { delete destroy_user_session_path }.to change(User.guests, :count).by(-1)
      expect(HealthRecord.where(user_id: guest.id)).to be_empty
    end

    it "期限切れのゲストは、次のゲストログインのときに削除される" do
      expired = User.create_guest!
      expired.update_column(:created_at, 2.days.ago)

      post guest_sign_in_path
      expect(User.exists?(expired.id)).to be false
    end

    it "ゲストのメールアドレスと推測しやすいパスワードでは、ログインできない" do
      guest = User.create_guest!

      post user_session_path, params: { user: { email: guest.email, password: "password123" } }
      get health_records_path
      expect(response).to redirect_to(new_user_session_path)
    end
  end

  describe "管理者のゲストログイン" do
    it "ゲスト管理者とデモ用ユーザー2人が作られ、ユーザー管理へ移動する" do
      expect { post guest_admin_sign_in_path }.to change(User.guests, :count).by(3)
      expect(response).to redirect_to(admin_users_path)

      admin = User.guests.find_by(admin: true)
      expect(admin).to be_guest
      expect(User.guests.where(guest_token: admin.guest_token).count).to eq 3
    end

    it "ログアウトすると、3人とも削除される" do
      post guest_admin_sign_in_path

      expect { delete destroy_user_session_path }.to change(User.guests, :count).by(-3)
    end
  end
end
