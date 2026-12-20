require "rails_helper"

RSpec.describe "管理者による業務データ管理", type: :request do
  let(:admin) { create(:user, admin: true) }
  let(:general) { create(:user) }
  let!(:owner) { create(:user) }
  let!(:record) { create(:health_record, user: owner) }
  let!(:checkup) { create(:medical_checkup, user: owner) }
  let!(:appointment) { create(:appointment, user: owner) }

  describe "ログインしていない場合" do
    it "一覧に入れず、ログイン画面へ移動する" do
      get admin_health_records_path
      expect(response).to redirect_to(new_user_session_path)
    end
  end

  describe "一般ユーザーの場合" do
    before { sign_in general }

    it "健康記録の一覧に入れない" do
      get admin_health_records_path
      expect(response).to redirect_to(root_path)
    end

    it "健診情報の一覧に入れない" do
      get admin_medical_checkups_path
      expect(response).to redirect_to(root_path)
    end

    it "受診計画の一覧に入れない" do
      get admin_appointments_path
      expect(response).to redirect_to(root_path)
    end

    it "削除もできない" do
      expect { delete admin_health_record_path(record) }.not_to change(HealthRecord, :count)
    end
  end

  describe "管理者の場合" do
    before { sign_in admin }

    it "3つの一覧が見られる" do
      get admin_health_records_path
      expect(response).to have_http_status(:ok)
      get admin_medical_checkups_path
      expect(response).to have_http_status(:ok)
      get admin_appointments_path
      expect(response).to have_http_status(:ok)
    end

    it "3つの詳細が見られる" do
      get admin_health_record_path(record)
      expect(response).to have_http_status(:ok)
      get admin_medical_checkup_path(checkup)
      expect(response).to have_http_status(:ok)
      get admin_appointment_path(appointment)
      expect(response).to have_http_status(:ok)
    end

    it "健康記録を削除できる" do
      expect { delete admin_health_record_path(record) }.to change(HealthRecord, :count).by(-1)
      expect(response).to redirect_to(admin_health_records_path)
    end

    it "健診情報を削除できる" do
      expect { delete admin_medical_checkup_path(checkup) }.to change(MedicalCheckup, :count).by(-1)
    end

    it "受診予定を削除できる" do
      expect { delete admin_appointment_path(appointment) }.to change(Appointment, :count).by(-1)
    end
  end

  describe "ゲスト管理者の場合" do
    let(:guest_admin) { User.create_guest_admin! }
    let(:demo_user) { User.guests.find_by!(guest_token: guest_admin.guest_token, admin: false) }
    let(:other_guest) { User.create_guest! }

    before { sign_in guest_admin }

    it "自分のセッションのデモデータだけが表示され、実ユーザーのデータは出ない" do
      demo_record = demo_user.health_records.first
      get admin_health_records_path
      expect(response.body).to include(%(href="/admin/health_records/#{demo_record.id}"))
      expect(response.body).not_to include(%(href="/admin/health_records/#{record.id}"))
    end

    it "ほかのゲストのデータは表示されない" do
      other_record = other_guest.health_records.first
      get admin_health_records_path
      expect(response.body).not_to include(%(href="/admin/health_records/#{other_record.id}"))
    end

    it "実ユーザーのデータの詳細は見られない" do
      get admin_health_record_path(record)
      expect(response).to have_http_status(:not_found)
    end

    it "削除はできない" do
      target = demo_user.health_records.first
      expect { delete admin_health_record_path(target) }.not_to change(HealthRecord, :count)
      expect(response).to redirect_to(admin_users_path)
    end
  end
end
