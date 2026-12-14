FactoryBot.define do
  factory :medical_checkup do
    user { nil }
    checkup_date { "2026-12-13" }
    institution_name { "MyString" }
    notes { "MyText" }
  end
end
