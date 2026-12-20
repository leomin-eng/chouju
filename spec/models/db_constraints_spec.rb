require "rails_helper"

# 入力制約を「アプリ層(バリデーション)」と「DB層(制約)」に分けて確認する。
RSpec.describe "DB制約とモデル検証の分担", type: :model do
  let(:user) { create(:user) }

  describe "受診予定の医療機関(必須)" do
    it "アプリ層: 空文字・未入力は無効" do
      expect(build(:appointment, user: user, institution_name: "")).not_to be_valid
      expect(build(:appointment, user: user, institution_name: nil)).not_to be_valid
    end

    it "DB層: NULLは保存できない" do
      appointment = build(:appointment, user: user, institution_name: nil)

      expect { appointment.save!(validate: false) }.to raise_error(ActiveRecord::NotNullViolation)
    end
  end

  describe "健康記録の身長(50〜250)" do
    it "DB層: 境界値250は保存できる" do
      expect { create(:health_record, user: user, height: 250.0) }.not_to raise_error
    end

    it "DB層: 範囲外は保存できない" do
      record = create(:health_record, user: user)

      expect { record.update_columns(height: 300) }.to raise_error(ActiveRecord::StatementInvalid)
    end
  end

  describe "検査値の桁数(8,2)" do
    let(:checkup) { create(:medical_checkup, user: user) }

    it "DB層: 上限999999.99は保存できる" do
      result = build(:checkup_result, medical_checkup: checkup, value: 999_999.99)

      expect { result.save!(validate: false) }.not_to raise_error
    end

    it "DB層: 桁あふれは保存できない" do
      result = build(:checkup_result, medical_checkup: checkup, value: 1_000_000)

      expect { result.save!(validate: false) }.to raise_error(ActiveRecord::ActiveRecordError)
    end
  end
end
