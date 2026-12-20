require "rails_helper"

RSpec.describe Appointment, type: :model do
  it "有効な値なら有効" do
    expect(build(:appointment)).to be_valid
  end

  it "ユーザーがなければ無効" do
    expect(build(:appointment, user: nil)).not_to be_valid
  end

  it "タイトルがなければ無効" do
    record = build(:appointment, title: "")
    expect(record).not_to be_valid
    expect(record.errors[:title]).to include("を入力してください")
  end

  it "タイトルが101文字なら無効、100文字なら有効" do
    expect(build(:appointment, title: "あ" * 101)).not_to be_valid
    expect(build(:appointment, title: "あ" * 100)).to be_valid
  end

  it "予定日時がなければ無効" do
    record = build(:appointment, scheduled_at: nil)
    expect(record).not_to be_valid
    expect(record.errors[:scheduled_at]).to include("を入力してください")
  end

  it "健診機関名が101文字なら無効" do
    expect(build(:appointment, institution_name: "あ" * 101)).not_to be_valid
  end

  it "備考が1001文字なら無効、1000文字なら有効" do
    expect(build(:appointment, notes: "あ" * 1001)).not_to be_valid
    expect(build(:appointment, notes: "あ" * 1000)).to be_valid
  end

  it "状態が不正な値なら無効" do
    expect(build(:appointment, status: "unknown")).not_to be_valid
  end

  it "状態の初期値は予定" do
    expect(Appointment.new.status).to eq "planned"
  end

  it "状態を日本語で表示できる" do
    expect(build(:appointment, status: :planned).status_text).to eq "予定"
    expect(build(:appointment, status: :completed).status_text).to eq "受診済み"
    expect(build(:appointment, status: :cancelled).status_text).to eq "中止"
  end

  describe ".in_month" do
    it "指定した月の予定だけを返す(月末・月初の境目も正しい)" do
      last_of_month = create(:appointment, scheduled_at: Time.zone.local(2026, 12, 31, 23, 0))
      first_of_next = create(:appointment, scheduled_at: Time.zone.local(2027, 1, 1, 0, 0))

      result = Appointment.in_month(Date.new(2026, 12, 15))

      expect(result).to include(last_of_month)
      expect(result).not_to include(first_of_next)
    end
  end

  describe ".upcoming_first" do
    it "予定日時の早い順に並ぶ" do
      later = create(:appointment, scheduled_at: Time.zone.local(2027, 2, 1, 10, 0))
      earlier = create(:appointment, scheduled_at: Time.zone.local(2027, 1, 1, 10, 0))

      expect(Appointment.where(id: [ earlier.id, later.id ]).upcoming_first.to_a).to eq [ earlier, later ]
    end
  end
end
