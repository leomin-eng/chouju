require "rails_helper"

RSpec.describe "健康記録", type: :request do
  let(:user) { create(:user) }
  let(:other_user) { create(:user, email: "other@example.com") }
  let(:valid_params) do
    {
      health_record: {
        recorded_at: 1.hour.ago.change(sec: 0),
        height: 170.5,
        weight: 65.2,
        body_fat_percentage: 20.1,
        blood_pressure_systolic: 120,
        blood_pressure_diastolic: 80,
        sleep_hours: 7.5
      }
    }
  end

  describe "未ログインの場合" do
    it "一覧はログイン画面へ移動する" do
      get health_records_path
      expect(response).to redirect_to(new_user_session_path)
    end

    it "登録できない" do
      expect { post health_records_path, params: valid_params }.not_to change(HealthRecord, :count)
      expect(response).to redirect_to(new_user_session_path)
    end
  end

  describe "GET /health_records" do
    before { sign_in user }

    it "自分の記録だけが、測定日時の新しい順に表示される" do
      create(:health_record, user: user, weight: 60.5, recorded_at: 2.days.ago)
      create(:health_record, user: user, weight: 61.5, recorded_at: 1.day.ago)
      create(:health_record, user: other_user, weight: 99.9)

      get health_records_path

      expect(response).to have_http_status(:ok)
      expect(response.body).not_to include("99.9")
      expect(response.body.index("61.5")).to be < response.body.index("60.5")
    end

    it "BMIが表示される" do
      create(:health_record, user: user, height: 170, weight: 65, recorded_at: 1.day.ago)

      get health_records_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("<td>22.5</td>")
    end

    it "身長が未入力でもBMI欄は「-」で表示され、エラーにならない" do
      create(:health_record, user: user, height: nil, weight: 65, recorded_at: 1.day.ago)

      get health_records_path

      expect(response).to have_http_status(:ok)
      expect(response.body).not_to include("22.5")
    end

    it "詳細画面にもBMIが表示される" do
      record = create(:health_record, user: user, height: 170, weight: 65, recorded_at: 1.day.ago)

      get health_record_path(record)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("<dt>BMI</dt>")
      expect(response.body).to include("<dd>22.5</dd>")
    end

    it "10件ずつ表示される" do
      11.times { |i| create(:health_record, user: user, recorded_at: (i + 1).days.ago) }

      get health_records_path
      expect(Nokogiri::HTML(response.body).css("tbody tr").size).to eq 10

      get health_records_path, params: { page: 2 }
      expect(Nokogiri::HTML(response.body).css("tbody tr").size).to eq 1
    end

    it "記録がなければ案内が表示される" do
      get health_records_path
      expect(response.body).to include("まだ記録がありません。")
    end
  end

  describe "GET /health_records/:id" do
    before { sign_in user }

    it "自分の記録の詳細が表示される" do
      record = create(:health_record, user: user, weight: 65.2)
      get health_record_path(record)
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("65.2 kg")
    end
  end

  describe "POST /health_records" do
    before { sign_in user }

    it "正しい入力なら登録できる" do
      expect { post health_records_path, params: valid_params }.to change(user.health_records, :count).by(1)
      follow_redirect!
      expect(response.body).to include("健康記録を登録しました。")
    end

    it "測定日時がなければ登録できず、エラーが表示される" do
      params = valid_params
      params[:health_record][:recorded_at] = ""
      expect { post health_records_path, params: params }.not_to change(HealthRecord, :count)
      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("測定日時を入力してください")
    end

    it "測定項目がすべて空なら登録できない" do
      params = { health_record: { recorded_at: 1.hour.ago.change(sec: 0) } }
      expect { post health_records_path, params: params }.not_to change(HealthRecord, :count)
      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("測定項目を1つ以上入力してください")
    end

    it "範囲外の値は登録できない" do
      params = valid_params
      params[:health_record][:weight] = 5
      expect { post health_records_path, params: params }.not_to change(HealthRecord, :count)
      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("件のエラーがあります")
    end

    it "他のユーザーのIDを送っても、自分の記録として登録される" do
      params = valid_params
      params[:health_record][:user_id] = other_user.id
      post health_records_path, params: params
      expect(HealthRecord.last.user).to eq user
    end
  end

  describe "PATCH /health_records/:id" do
    before { sign_in user }

    it "正しい入力なら更新できる" do
      record = create(:health_record, user: user, weight: 60.0)
      patch health_record_path(record), params: { health_record: { weight: 62.5 } }
      expect(response).to redirect_to(health_record_path(record))
      expect(record.reload.weight).to eq 62.5
    end

    it "不正な入力なら更新できず、エラーが表示される" do
      record = create(:health_record, user: user, weight: 60.0)
      patch health_record_path(record), params: { health_record: { weight: 5 } }
      expect(response).to have_http_status(:unprocessable_content)
      expect(record.reload.weight).to eq 60.0
    end
  end

  describe "DELETE /health_records/:id" do
    before { sign_in user }

    it "自分の記録を削除できる" do
      record = create(:health_record, user: user)
      expect { delete health_record_path(record) }.to change(HealthRecord, :count).by(-1)
      expect(response).to redirect_to(health_records_path)
    end
  end

  describe "他のユーザーの記録" do
    let!(:others_record) { create(:health_record, user: other_user, weight: 70.0) }

    before { sign_in user }

    it "閲覧できない" do
      get health_record_path(others_record)
      expect(response).to have_http_status(:not_found)
    end

    it "編集画面を開けない" do
      get edit_health_record_path(others_record)
      expect(response).to have_http_status(:not_found)
    end

    it "更新できない" do
      patch health_record_path(others_record), params: { health_record: { weight: 80.0 } }
      expect(response).to have_http_status(:not_found)
      expect(others_record.reload.weight).to eq 70.0
    end

    it "削除できない" do
      expect { delete health_record_path(others_record) }.not_to change(HealthRecord, :count)
      expect(response).to have_http_status(:not_found)
    end
  end
end
