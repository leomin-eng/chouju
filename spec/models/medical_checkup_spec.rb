require "rails_helper"

RSpec.describe MedicalCheckup, type: :model do
  describe "バリデーション" do
    it "有効な属性なら有効である" do
      expect(build(:medical_checkup)).to be_valid
    end

    it "ユーザーがなければ無効である" do
      expect(build(:medical_checkup, user: nil)).not_to be_valid
    end

    it "健診日がなければ無効である" do
      checkup = build(:medical_checkup, checkup_date: nil)
      expect(checkup).not_to be_valid
      expect(checkup.errors[:checkup_date]).to include("を入力してください")
    end

    it "健診日が今日なら有効である" do
      expect(build(:medical_checkup, checkup_date: Date.current)).to be_valid
    end

    it "健診日が未来なら無効である" do
      checkup = build(:medical_checkup, checkup_date: Date.current + 1)
      expect(checkup).not_to be_valid
      expect(checkup.errors[:checkup_date]).to include("は今日以前の日付にしてください")
    end

    it "機関名がなければ無効である" do
      checkup = build(:medical_checkup, institution_name: "")
      expect(checkup).not_to be_valid
      expect(checkup.errors[:institution_name]).to include("を入力してください")
    end

    it "機関名が100文字なら有効、101文字なら無効である" do
      expect(build(:medical_checkup, institution_name: "あ" * 100)).to be_valid
      expect(build(:medical_checkup, institution_name: "あ" * 101)).not_to be_valid
    end

    it "備考が1000文字なら有効、1001文字なら無効である" do
      expect(build(:medical_checkup, notes: "あ" * 1000)).to be_valid
      expect(build(:medical_checkup, notes: "あ" * 1001)).not_to be_valid
    end
  end

  describe "関連" do
    it "健診を削除すると、検査結果も削除される" do
      checkup = create(:medical_checkup)
      create(:checkup_result, medical_checkup: checkup)

      expect { checkup.destroy }.to change(CheckupResult, :count).by(-1)
    end
  end

  describe ".recent_first" do
    it "健診日の新しい順に並ぶ" do
      user = create(:user)
      old = create(:medical_checkup, user: user, checkup_date: 10.days.ago.to_date)
      new = create(:medical_checkup, user: user, checkup_date: 1.day.ago.to_date)

      expect(user.medical_checkups.recent_first).to eq([ new, old ])
    end
  end
end
