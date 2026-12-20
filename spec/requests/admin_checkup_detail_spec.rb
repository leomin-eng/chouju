require "rails_helper"

RSpec.describe "管理画面の健診詳細と削除時の整合", type: :request do
  let(:owner) { create(:user) }
  let!(:checkup) { create(:medical_checkup, user: owner) }

  before do
    create(:checkup_result, medical_checkup: checkup, item_name: "LDLコレステロール", value: 145.5, unit: "mg/dL", judgement: "要経過観察")
    create(:checkup_result, medical_checkup: checkup, item_name: "HbA1c", value: 5.6, unit: "%", judgement: "正常")
  end

  context "通常の管理者" do
    before { sign_in create(:user, admin: true) }

    it "健診詳細に検査結果(項目・値・単位・判定)が表示される" do
      get admin_medical_checkup_path(checkup)
      expect(response.body).to include("LDLコレステロール", "145.5", "mg/dL", "要経過観察")
      expect(response.body).to include("HbA1c", "5.6", "正常")
    end

    it "健診を削除すると検査結果も削除され、孤立した検査結果は残らない" do
      expect { delete admin_medical_checkup_path(checkup) }
        .to change(MedicalCheckup, :count).by(-1)
        .and change(CheckupResult, :count).by(-2)
      expect(CheckupResult.where(medical_checkup_id: checkup.id)).to be_empty
      expect(User.exists?(owner.id)).to be true
    end
  end

  context "ゲスト管理者" do
    let(:guest_admin) { User.create_guest_admin! }
    let!(:own_checkup) { create(:medical_checkup, user: guest_admin) }

    before do
      create(:checkup_result, medical_checkup: own_checkup)
      sign_in guest_admin
    end

    it "健診の削除は拒否され、検査結果は残る" do
      expect { delete admin_medical_checkup_path(own_checkup) }
        .not_to change(CheckupResult, :count)
      expect(MedicalCheckup.exists?(own_checkup.id)).to be true
    end

    it "通常ユーザーの健診詳細は見られない" do
      get admin_medical_checkup_path(checkup)
      expect(response).to have_http_status(:not_found)
    end
  end
end
