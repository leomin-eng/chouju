User.find_or_create_by!(email: "admin@example.com") do |user|
  user.name = "管理者"
  user.password = "password123"
  user.admin = true
end

User.find_or_create_by!(email: "user@example.com") do |user|
  user.name = "一般ユーザー"
  user.password = "password123"
end
