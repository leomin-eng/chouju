FactoryBot.define do
  factory :appointment do
    association :user
    sequence(:title) { |n| "健診 #{n}" }
    scheduled_at { 1.week.from_now.change(sec: 0) }
    institution_name { "ChouJuクリニック" }
    status { :planned }
    notes { "" }
  end
end
