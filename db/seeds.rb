# 開発環境のデモデータです。本番環境では実行しません。
if Rails.env.production?
  abort "本番環境ではシードを実行しません。"
end

password = "password123"

# ユーザー(管理者1、一般1、デモ4)
User.find_or_create_by!(email: "admin@example.com") do |user|
  user.name = "管理者"
  user.password = password
  user.admin = true
end

general_user = User.find_or_create_by!(email: "user@example.com") do |user|
  user.name = "一般ユーザー"
  user.password = password
end

(1..4).each do |n|
  User.find_or_create_by!(email: "demo#{n}@example.com") do |user|
    user.name = "デモユーザー#{n}"
    user.password = password
  end
end

# 健康記録(直近7日分)
7.times do |i|
  recorded_at = (i + 1).days.ago.beginning_of_day + 8.hours

  HealthRecord.find_or_create_by!(user: general_user, recorded_at: recorded_at) do |record|
    record.height = 170.5
    record.weight = (68.0 - i * 0.3).round(1)
    record.body_fat_percentage = (22.0 - i * 0.2).round(1)
    record.blood_pressure_systolic = 120 + i
    record.blood_pressure_diastolic = 78 + i
    record.sleep_hours = 6.5 + (i % 3) * 0.5
  end
end

# 健診と検査結果(毎年1回、5年分)
limits = {
  "LDLコレステロール" => [ 120, 140 ],
  "空腹時血糖" => [ 100, 126 ],
  "中性脂肪" => [ 150, 300 ]
}

judge = lambda do |name, value|
  normal, caution = limits.fetch(name)
  if value < normal
    "正常"
  elsif value < caution
    "要経過観察"
  else
    "要再検査"
  end
end

checkups = [
  { date: Date.new(2022, 6, 15), institution: "さくら健診センター", values: [ 145, 108, 180 ] },
  { date: Date.new(2023, 6, 14), institution: "さくら健診センター", values: [ 138, 104, 165 ] },
  { date: Date.new(2024, 6, 12), institution: "みどり総合病院", values: [ 130, 101, 150 ] },
  { date: Date.new(2025, 6, 11), institution: "みどり総合病院", values: [ 122, 98, 135 ] },
  { date: Date.new(2026, 6, 10), institution: "みどり総合病院", values: [ 115, 95, 120 ] }
]

checkups.each do |data|
  checkup = MedicalCheckup.find_or_create_by!(user: general_user, checkup_date: data[:date]) do |c|
    c.institution_name = data[:institution]
    c.notes = "デモデータです。"
  end

  limits.keys.each_with_index do |name, index|
    value = data[:values][index]

    CheckupResult.find_or_create_by!(medical_checkup: checkup, item_name: name) do |result|
      result.value = value
      result.unit = "mg/dL"
      result.judgement = judge.call(name, value)
    end
  end
end

puts "ユーザー: #{User.count}件"
puts "健康記録: #{HealthRecord.count}件"
puts "健診: #{MedicalCheckup.count}件"
puts "検査結果: #{CheckupResult.count}件"

# 受診予定(5件以上。日付は固定にして、再実行しても重複しない)
appointments = [
  { title: "年次健診", at: Time.zone.local(2026, 12, 28, 9, 0), facility: "みどり総合病院", status: :planned },
  { title: "歯科検診", at: Time.zone.local(2027, 1, 12, 14, 30), facility: "さくら歯科クリニック", status: :planned },
  { title: "眼科受診", at: Time.zone.local(2027, 2, 3, 10, 0), facility: "ひかり眼科", status: :planned },
  { title: "内科の再検査", at: Time.zone.local(2026, 11, 20, 11, 0), facility: "みどり総合病院", status: :completed },
  { title: "整形外科の診察", at: Time.zone.local(2026, 10, 5, 16, 0), facility: "あおぞら整形外科", status: :cancelled },
  { title: "予防接種", at: Time.zone.local(2027, 3, 8, 15, 0), facility: "さくら健診センター", status: :planned }
]

appointments.each do |data|
  Appointment.find_or_create_by!(user: general_user, title: data[:title], scheduled_at: data[:at]) do |a|
    a.institution_name = data[:facility]
    a.status = data[:status]
    a.notes = "デモデータです。"
  end
end

puts "受診予定: #{Appointment.count}件"
