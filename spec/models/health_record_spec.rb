require "rails_helper"

RSpec.describe HealthRecord, type: :model do
  it "有効な値なら有効" do
    expect(build(:health_record)).to be_valid
  end

  it "ユーザーがなければ無効" do
    record = build(:health_record, user: nil)
    expect(record).not_to be_valid
  end

  it "測定日時がなければ無効" do
    record = build(:health_record, recorded_at: nil)
    expect(record).not_to be_valid
    expect(record.errors[:recorded_at]).to include("を入力してください")
  end

  it "未来の測定日時は無効" do
    record = build(:health_record, recorded_at: 1.day.from_now)
    expect(record).not_to be_valid
    expect(record.errors[:recorded_at]).to include("は未来の日時にできません")
  end

  it "身長が範囲外なら無効" do
    expect(build(:health_record, height: 49.9)).not_to be_valid
    expect(build(:health_record, height: 250.1)).not_to be_valid
  end

  it "最低血圧が最高血圧を超えると無効" do
    record = build(:health_record, blood_pressure_systolic: 100, blood_pressure_diastolic: 110)
    expect(record).not_to be_valid
    expect(record.errors[:blood_pressure_diastolic]).to include("は最高血圧以下にしてください")
  end

  it "血圧は整数のみ有効" do
    expect(build(:health_record, blood_pressure_systolic: 120.5)).not_to be_valid
  end

  it "測定項目がすべて空なら無効" do
    record = build(:health_record, height: nil, weight: nil, body_fat_percentage: nil,
                   blood_pressure_systolic: nil, blood_pressure_diastolic: nil, sleep_hours: nil)
    expect(record).not_to be_valid
    expect(record.errors[:base]).to include("測定項目を1つ以上入力してください")
  end

  it "測定項目が1つだけでも有効" do
    record = build(:health_record, height: nil, body_fat_percentage: nil,
                   blood_pressure_systolic: nil, blood_pressure_diastolic: nil, sleep_hours: nil)
    expect(record).to be_valid
  end

  it "recent_first は測定日時の新しい順に並ぶ" do
    user = create(:user)
    old = create(:health_record, user: user, recorded_at: 3.days.ago)
    recent = create(:health_record, user: user, recorded_at: 1.day.ago)
    expect(user.health_records.recent_first).to eq([ recent, old ])
  end

  describe "#bmi" do
    it "身長と体重からBMIを小数第1位まで計算する" do
      record = build(:health_record, height: 170, weight: 65)
      expect(record.bmi).to eq 22.5
    end

    it "身長が未入力ならnilを返す" do
      record = build(:health_record, height: nil, weight: 65)
      expect(record.bmi).to be_nil
    end

    it "体重が未入力ならnilを返す" do
      record = build(:health_record, height: 170, weight: nil)
      expect(record.bmi).to be_nil
    end

    it "身長が0でも異常終了せずnilを返す" do
      record = build(:health_record, height: 0, weight: 65)
      expect(record.bmi).to be_nil
    end

    it "体重が0ならnilを返す" do
      record = build(:health_record, height: 170, weight: 0)
      expect(record.bmi).to be_nil
    end
  end
end
