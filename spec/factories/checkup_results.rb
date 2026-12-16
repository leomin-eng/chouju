FactoryBot.define do
  factory :checkup_result do
    medical_checkup
    item_name { "LDLコレステロール" }
    value { 120.5 }
    unit { "mg/dL" }
    judgement { "正常" }
  end
end
