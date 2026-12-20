class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :rememberable, :validatable

  GUEST_EMAIL = "guest@example.com".freeze
  GUEST_ADMIN_EMAIL = "guest_admin@example.com".freeze

  has_many :health_records, dependent: :destroy
  has_many :medical_checkups, dependent: :destroy
  has_many :appointments, dependent: :destroy
  has_many :checkup_results, through: :medical_checkups

  validates :name, presence: true, length: { maximum: 255 }

  def self.guest
    find_or_create_by!(email: GUEST_EMAIL) do |user|
      user.name = "ゲストユーザー"
      user.password = SecureRandom.urlsafe_base64(24)
    end
  end

  def self.guest_admin
    find_or_create_by!(email: GUEST_ADMIN_EMAIL) do |user|
      user.name = "ゲスト管理者"
      user.password = SecureRandom.urlsafe_base64(24)
      user.admin = true
    end
  end

  def guest?
    [ GUEST_EMAIL, GUEST_ADMIN_EMAIL ].include?(email)
  end
  # ゲストが見るとき、本物のユーザーの個人情報は伏せて表示する
  def email_for(viewer)
    return email unless viewer.guest? && !guest?

    "#{email.first(2)}***"
  end

  def name_for(viewer)
    return name unless viewer.guest? && !guest?

    "#{name.first(1)}***"
  end
end
