FactoryBot.define do
  factory :health_record do
    user
    height { 170.0 }
    weight { 60.0 }
    body_fat_percentage { 20.0 }
    blood_pressure_systolic { 120 }
    blood_pressure_diastolic { 80 }
    sleep_hours { 7.0 }
    recorded_at { 1.hour.ago.change(sec: 0) }
  end
end
