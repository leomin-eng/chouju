FactoryBot.define do
  factory :checkup_result do
    medical_checkup { nil }
    item_name { "MyString" }
    value { "9.99" }
    unit { "MyString" }
    judgement { "MyString" }
  end
end
