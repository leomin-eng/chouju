require "rails_helper"

RSpec.describe "健診情報", type: :request do
  let(:user) { create(:user) }
  let(:other_user) { create(:user) }
  let(:valid_params) do
    { medical_checkup: { checkup_date: 1.day.ago.to_date, institution_name: "テスト医院", notes: "メモ" } }
  end

  describe "未ログインの場合" do
    it "一覧はログイン画面へ移動する" do
      get medical_checkups_path
      expect(response).to redirect_to(new_user_session_path)
    end

    it "登録できない" do
      expect { post medical_checkups_path, params: valid_params }.not_to change(MedicalCheckup, :count)
      expect(response).to redirect_to(new_user_session_path)
    end
  end

  describe "ログイン済みの場合" do
    before { sign_in user }

    describe "一覧" do
      it "自分の健診だけ表示する" do
        create(:medical_checkup, user: user, institution_name: "自分の医院")
        create(:medical_checkup, user: other_user, institution_name: "他人の医院")

        get medical_checkups_path

        expect(response).to have_http_status(:ok)
        expect(response.body).to include("自分の医院")
        expect(response.body).not_to include("他人の医院")
      end

      it "健診日の新しい順に表示する" do
        create(:medical_checkup, user: user, institution_name: "古い医院", checkup_date: 10.days.ago.to_date)
        create(:medical_checkup, user: user, institution_name: "新しい医院", checkup_date: 1.day.ago.to_date)

        get medical_checkups_path

        expect(response.body.index("新しい医院")).to be < response.body.index("古い医院")
      end

      it "10件ずつ表示する" do
        create_list(:medical_checkup, 11, user: user)

        get medical_checkups_path
        assert_select "tbody tr", 10

        get medical_checkups_path(page: 2)
        assert_select "tbody tr", 1
      end

      it "健診がなければ案内を表示する" do
        get medical_checkups_path
        expect(response.body).to include("健診情報はまだありません")
      end
    end

    describe "詳細" do
      it "自分の健診と検査結果を表示する" do
        checkup = create(:medical_checkup, user: user, institution_name: "自分の医院")
        create(:checkup_result, medical_checkup: checkup, item_name: "中性脂肪")

        get medical_checkup_path(checkup)

        expect(response).to have_http_status(:ok)
        expect(response.body).to include("自分の医院")
        expect(response.body).to include("中性脂肪")
      end
    end

    describe "登録" do
      it "新規登録画面を表示する" do
        get new_medical_checkup_path
        expect(response).to have_http_status(:ok)
      end

      it "正しい入力なら登録できる" do
        expect { post medical_checkups_path, params: valid_params }.to change(user.medical_checkups, :count).by(1)
        expect(response).to redirect_to(medical_checkup_path(MedicalCheckup.last))
      end

      it "user_idを送っても、本人の健診として登録される" do
        params = valid_params
        params[:medical_checkup][:user_id] = other_user.id

        post medical_checkups_path, params: params

        expect(MedicalCheckup.last.user).to eq(user)
      end

      it "機関名が空なら登録できない" do
        params = { medical_checkup: { checkup_date: 1.day.ago.to_date, institution_name: "" } }

        expect { post medical_checkups_path, params: params }.not_to change(MedicalCheckup, :count)
        expect(response).to have_http_status(:unprocessable_content)
        expect(response.body).to include("機関名を入力してください")
      end

      it "健診日が未来なら登録できない" do
        params = { medical_checkup: { checkup_date: Date.current + 1, institution_name: "テスト医院" } }

        expect { post medical_checkups_path, params: params }.not_to change(MedicalCheckup, :count)
        expect(response).to have_http_status(:unprocessable_content)
        expect(response.body).to include("健診日は今日以前の日付にしてください")
      end
    end

    describe "更新" do
      let!(:checkup) { create(:medical_checkup, user: user, institution_name: "変更前") }

      it "正しい入力なら更新できる" do
        patch medical_checkup_path(checkup), params: { medical_checkup: { institution_name: "変更後" } }

        expect(response).to redirect_to(medical_checkup_path(checkup))
        expect(checkup.reload.institution_name).to eq("変更後")
      end

      it "機関名が空なら更新できない" do
        patch medical_checkup_path(checkup), params: { medical_checkup: { institution_name: "" } }

        expect(response).to have_http_status(:unprocessable_content)
        expect(checkup.reload.institution_name).to eq("変更前")
      end
    end

    describe "削除" do
      it "健診と、その検査結果が削除される" do
        checkup = create(:medical_checkup, user: user)
        create(:checkup_result, medical_checkup: checkup)

        expect { delete medical_checkup_path(checkup) }.to change(MedicalCheckup, :count).by(-1)
          .and change(CheckupResult, :count).by(-1)
        expect(response).to redirect_to(medical_checkups_path)
      end
    end

    describe "他人の健診" do
      let!(:other_checkup) { create(:medical_checkup, user: other_user, institution_name: "他人の医院") }

      it "詳細を表示できない" do
        get medical_checkup_path(other_checkup)
        expect(response).to have_http_status(:not_found)
      end

      it "編集画面を表示できない" do
        get edit_medical_checkup_path(other_checkup)
        expect(response).to have_http_status(:not_found)
      end

      it "更新できない" do
        patch medical_checkup_path(other_checkup), params: { medical_checkup: { institution_name: "乗っ取り" } }

        expect(response).to have_http_status(:not_found)
        expect(other_checkup.reload.institution_name).to eq("他人の医院")
      end

      it "削除できない" do
        expect { delete medical_checkup_path(other_checkup) }.not_to change(MedicalCheckup, :count)
        expect(response).to have_http_status(:not_found)
      end
    end
  end
end
