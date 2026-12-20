require "rails_helper"

RSpec.describe "受診予定", type: :request do
  let(:user) { create(:user) }
  let(:other_user) { create(:user, email: "other@example.com") }
  let(:valid_params) do
    {
      appointment: {
        title: "年次健診", scheduled_at: "2027-01-15T10:00",
        institution_name: "ChouJuクリニック", status: "planned", notes: "空腹で行く"
      }
    }
  end

  describe "未ログインの場合" do
    it "一覧はログイン画面へ移動する" do
      get appointments_path
      expect(response).to redirect_to(new_user_session_path)
    end

    it "登録できない" do
      expect { post appointments_path, params: valid_params }.not_to change(Appointment, :count)
      expect(response).to redirect_to(new_user_session_path)
    end
  end

  describe "ログイン中" do
    before { sign_in user }

    it "一覧は自分の予定だけを、予定日時の早い順に表示する" do
      create(:appointment, user: user, title: "あとの予定", scheduled_at: Time.zone.local(2027, 3, 1, 10, 0))
      create(:appointment, user: user, title: "さきの予定", scheduled_at: Time.zone.local(2027, 2, 1, 10, 0))
      create(:appointment, user: other_user, title: "他人の予定")

      get appointments_path

      expect(response).to have_http_status(:ok)
      expect(response.body).not_to include("他人の予定")
      expect(response.body.index("さきの予定")).to be < response.body.index("あとの予定")
    end

    it "予定を登録できる" do
      expect { post appointments_path, params: valid_params }.to change(user.appointments, :count).by(1)
      expect(response).to redirect_to(appointment_path(Appointment.last))
    end

    it "タイトルが空なら登録できず、エラーが表示される" do
      params = valid_params.deep_merge(appointment: { title: "" })
      expect { post appointments_path, params: params }.not_to change(Appointment, :count)
      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("タイトルを入力してください")
    end

    it "不正な状態は登録できない" do
      params = valid_params.deep_merge(appointment: { status: "unknown" })
      expect { post appointments_path, params: params }.not_to change(Appointment, :count)
      expect(response).to have_http_status(:unprocessable_content)
    end

    it "登録画面・詳細画面・編集画面を表示できる" do
      record = create(:appointment, user: user, title: "表示確認の予定")
      get new_appointment_path
      expect(response).to have_http_status(:ok)
      get appointment_path(record)
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("表示確認の予定")
      get edit_appointment_path(record)
      expect(response).to have_http_status(:ok)
    end

    it "予定を更新できる" do
      record = create(:appointment, user: user)
      patch appointment_path(record), params: { appointment: { title: "変更後", status: "completed" } }
      expect(response).to redirect_to(appointment_path(record))
      expect(record.reload.title).to eq "変更後"
      expect(record.status).to eq "completed"
    end

    it "予定を削除できる" do
      record = create(:appointment, user: user)
      expect { delete appointment_path(record) }.to change(Appointment, :count).by(-1)
      expect(response).to redirect_to(appointments_path)
    end

    context "他のユーザーの予定に対して" do
      let!(:other) { create(:appointment, user: other_user, title: "他人の予定") }

      it "詳細を表示できない" do
        get appointment_path(other)
        expect(response).to have_http_status(:not_found)
      end

      it "更新できない" do
        patch appointment_path(other), params: { appointment: { title: "乗っ取り" } }
        expect(response).to have_http_status(:not_found)
        expect(other.reload.title).to eq "他人の予定"
      end

      it "削除できない" do
        expect { delete appointment_path(other) }.not_to change(Appointment, :count)
        expect(response).to have_http_status(:not_found)
      end
    end
  end
end
