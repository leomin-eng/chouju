FactoryBot.define do
  factory :medical_checkup do
    user
    checkup_date { 1.day.ago.to_date }
    institution_name { "テスト医院" }
    notes { "特記事項なし" }
  end
end
