require "rails_helper"

RSpec.describe CheckupResult, type: :model do
  describe "バリデーション" do
    it "有効な属性なら有効である" do
      expect(build(:checkup_result)).to be_valid
    end

    it "健診がなければ無効である" do
      expect(build(:checkup_result, medical_checkup: nil)).not_to be_valid
    end

    it "検査項目名がなければ無効である" do
      result = build(:checkup_result, item_name: "")
      expect(result).not_to be_valid
      expect(result.errors[:item_name]).to include("を入力してください")
    end

    it "検査項目名が50文字なら有効、51文字なら無効である" do
      expect(build(:checkup_result, item_name: "あ" * 50)).to be_valid
      expect(build(:checkup_result, item_name: "あ" * 51)).not_to be_valid
    end

    it "測定値がなければ無効である" do
      result = build(:checkup_result, value: nil)
      expect(result).not_to be_valid
      expect(result.errors[:value]).to include("を入力してください")
    end

    it "測定値が0なら有効、マイナスなら無効である" do
      expect(build(:checkup_result, value: 0)).to be_valid
      expect(build(:checkup_result, value: -1)).not_to be_valid
    end

    it "測定値が大きすぎると無効である" do
      expect(build(:checkup_result, value: 100_000_000)).not_to be_valid
    end

    it "単位が20文字なら有効、21文字なら無効である" do
      expect(build(:checkup_result, unit: "a" * 20)).to be_valid
      expect(build(:checkup_result, unit: "a" * 21)).not_to be_valid
    end

    it "判定は決められた値なら有効である" do
      CheckupResult::JUDGEMENTS.each do |judgement|
        expect(build(:checkup_result, judgement: judgement)).to be_valid
      end
    end

    it "判定が空なら有効である" do
      expect(build(:checkup_result, judgement: "")).to be_valid
    end

    it "判定が決められた値以外なら無効である" do
      expect(build(:checkup_result, judgement: "不明")).not_to be_valid
    end
  end
end
