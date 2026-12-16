require "rails_helper"

RSpec.describe "検査結果", type: :request do
  let(:user) { create(:user) }
  let(:other_user) { create(:user) }
  let!(:checkup) { create(:medical_checkup, user: user) }
  let(:valid_params) do
    { checkup_result: { item_name: "LDLコレステロール", value: "120.5", unit: "mg/dL", judgement: "正常" } }
  end

  describe "未ログインの場合" do
    it "登録できない" do
      expect { post medical_checkup_checkup_results_path(checkup), params: valid_params }
        .not_to change(CheckupResult, :count)
      expect(response).to redirect_to(new_user_session_path)
    end

    it "比較画面はログイン画面へ移動する" do
      get checkup_results_path
      expect(response).to redirect_to(new_user_session_path)
    end
  end

  describe "ログイン済みの場合" do
    before { sign_in user }

    describe "登録" do
      it "追加画面を表示する" do
        get new_medical_checkup_checkup_result_path(checkup)
        expect(response).to have_http_status(:ok)
      end

      it "正しい入力なら登録できる" do
        expect { post medical_checkup_checkup_results_path(checkup), params: valid_params }
          .to change(checkup.checkup_results, :count).by(1)
        expect(response).to redirect_to(medical_checkup_path(checkup))
      end

      it "1回の健診に複数の検査結果を登録できる" do
        post medical_checkup_checkup_results_path(checkup), params: valid_params
        post medical_checkup_checkup_results_path(checkup),
             params: { checkup_result: { item_name: "中性脂肪", value: "90", unit: "mg/dL" } }

        expect(checkup.checkup_results.count).to eq(2)
      end

      it "測定値が空なら登録できない" do
        params = { checkup_result: { item_name: "LDLコレステロール", value: "" } }

        expect { post medical_checkup_checkup_results_path(checkup), params: params }
          .not_to change(CheckupResult, :count)
        expect(response).to have_http_status(:unprocessable_content)
        expect(response.body).to include("測定値を入力してください")
      end

      it "判定が決められた値以外なら登録できない" do
        params = { checkup_result: { item_name: "LDLコレステロール", value: "120", judgement: "不明" } }

        expect { post medical_checkup_checkup_results_path(checkup), params: params }
          .not_to change(CheckupResult, :count)
        expect(response).to have_http_status(:unprocessable_content)
      end
    end

    describe "更新" do
      let!(:result) { create(:checkup_result, medical_checkup: checkup, value: 100) }

      it "編集画面を表示する" do
        get edit_medical_checkup_checkup_result_path(checkup, result)
        expect(response).to have_http_status(:ok)
      end

      it "正しい入力なら更新できる" do
        patch medical_checkup_checkup_result_path(checkup, result), params: { checkup_result: { value: "130" } }

        expect(response).to redirect_to(medical_checkup_path(checkup))
        expect(result.reload.value).to eq(130)
      end

      it "不正な入力なら更新できない" do
        patch medical_checkup_checkup_result_path(checkup, result), params: { checkup_result: { value: "-1" } }

        expect(response).to have_http_status(:unprocessable_content)
        expect(result.reload.value).to eq(100)
      end
    end

    describe "削除" do
      it "検査結果を削除できる" do
        result = create(:checkup_result, medical_checkup: checkup)

        expect { delete medical_checkup_checkup_result_path(checkup, result) }
          .to change(CheckupResult, :count).by(-1)
        expect(response).to redirect_to(medical_checkup_path(checkup))
      end
    end

    describe "他人の健診・検査結果" do
      let!(:other_checkup) { create(:medical_checkup, user: other_user) }
      let!(:other_result) { create(:checkup_result, medical_checkup: other_checkup, value: 50) }

      it "他人の健診に検査結果を追加できない" do
        expect { post medical_checkup_checkup_results_path(other_checkup), params: valid_params }
          .not_to change(CheckupResult, :count)
        expect(response).to have_http_status(:not_found)
      end

      it "他人の健診の追加画面を表示できない" do
        get new_medical_checkup_checkup_result_path(other_checkup)
        expect(response).to have_http_status(:not_found)
      end

      it "他人の検査結果を更新できない" do
        patch medical_checkup_checkup_result_path(other_checkup, other_result),
              params: { checkup_result: { value: "999" } }

        expect(response).to have_http_status(:not_found)
        expect(other_result.reload.value).to eq(50)
      end

      it "他人の検査結果を削除できない" do
        expect { delete medical_checkup_checkup_result_path(other_checkup, other_result) }
          .not_to change(CheckupResult, :count)
        expect(response).to have_http_status(:not_found)
      end

      it "自分の健診のIDで、他人の検査結果を更新できない(親子関係の検証)" do
        patch medical_checkup_checkup_result_path(checkup, other_result),
              params: { checkup_result: { value: "999" } }

        expect(response).to have_http_status(:not_found)
        expect(other_result.reload.value).to eq(50)
      end

      it "自分の健診のIDで、他人の検査結果を削除できない(親子関係の検証)" do
        expect { delete medical_checkup_checkup_result_path(checkup, other_result) }
          .not_to change(CheckupResult, :count)
        expect(response).to have_http_status(:not_found)
      end
    end

    describe "検査項目ごとの比較" do
      it "項目を選ばなくても表示できる" do
        create(:checkup_result, medical_checkup: checkup, item_name: "中性脂肪")

        get checkup_results_path

        expect(response).to have_http_status(:ok)
        expect(response.body).to include("中性脂肪")
      end

      it "同じ項目を、健診日の古い順に並べる" do
        new_checkup = create(:medical_checkup, user: user, checkup_date: 1.day.ago.to_date)
        old_checkup = create(:medical_checkup, user: user, checkup_date: 10.days.ago.to_date)
        create(:checkup_result, medical_checkup: new_checkup, item_name: "LDLコレステロール", value: 222.5)
        create(:checkup_result, medical_checkup: old_checkup, item_name: "LDLコレステロール", value: 111.5)

        get checkup_results_path(item_name: "LDLコレステロール")

        expect(response.body.index("111.5")).to be < response.body.index("222.5")
      end

      it "他人の検査結果は表示しない" do
        other_checkup = create(:medical_checkup, user: other_user)
        create(:checkup_result, medical_checkup: other_checkup, item_name: "LDLコレステロール", value: 999.5)
        create(:checkup_result, medical_checkup: checkup, item_name: "LDLコレステロール", value: 111.5)

        get checkup_results_path(item_name: "LDLコレステロール")

        expect(response.body).to include("111.5")
        expect(response.body).not_to include("999.5")
      end
    end
  end
end
