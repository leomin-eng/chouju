class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :rememberable, :validatable

  # ゲストのアカウントは、ログインのたびに専用に作り、この時間を過ぎたら自動で削除する
  GUEST_LIFETIME = 1.day

  has_many :health_records, dependent: :destroy
  has_many :medical_checkups, dependent: :destroy
  has_many :appointments, dependent: :destroy
  has_many :checkup_results, through: :medical_checkups

  validates :name, presence: true, length: { maximum: 255 }

  scope :guests, -> { where(guest: true) }
  scope :regular, -> { where(guest: false) }

  # 期限切れのゲストと、そのデータを削除する
  def self.purge_expired_guests
    guests.where(created_at: ...GUEST_LIFETIME.ago).find_each(&:destroy)
  end

  # 一般ゲスト: ログインのたびに、専用のアカウントとデモデータを作る
  def self.create_guest!
    purge_expired_guests
    transaction do
      create_guest_user!(token: SecureRandom.hex(16), name: "ゲストユーザー").tap(&:create_sample_data!)
    end
  end

  # 管理者ゲスト: 専用の管理者と、デモ用の一般ユーザー2人を作る(同じ目印の中だけを管理できる)
  def self.create_guest_admin!
    purge_expired_guests
    transaction do
      token = SecureRandom.hex(16)
      [ "デモ太郎", "デモ花子" ].each do |demo_name|
        create_guest_user!(token: token, name: demo_name).create_sample_data!
      end
      create_guest_user!(token: token, name: "ゲスト管理者", admin: true)
    end
  end

  def self.create_guest_user!(token:, name:, admin: false)
    create!(
      name: name,
      email: "guest-#{SecureRandom.hex(8)}@example.com",
      password: SecureRandom.urlsafe_base64(24),
      admin: admin,
      guest: true,
      guest_token: token
    )
  end
  private_class_method :create_guest_user!

  # デモ用のデータ(ゲストが、すぐに画面を試せるようにする)
  def create_sample_data!
    [ 65.4, 65.0, 64.6 ].each_with_index do |weight, index|
      health_records.create!(
        height: 170.0, weight: weight, body_fat_percentage: 20.0,
        blood_pressure_systolic: 120, blood_pressure_diastolic: 80, sleep_hours: 7.0,
        recorded_at: (index + 1).days.ago
      )
    end
    older = medical_checkups.create!(checkup_date: 60.days.ago.to_date, institution_name: "デモ健診センター", notes: "デモ用のデータです")
    latest = medical_checkups.create!(checkup_date: 30.days.ago.to_date, institution_name: "デモ健診センター", notes: "デモ用のデータです")
    older.checkup_results.create!(item_name: "LDLコレステロール", value: 148.0, unit: "mg/dL", judgement: "要再検査")
    latest.checkup_results.create!(item_name: "LDLコレステロール", value: 128.5, unit: "mg/dL", judgement: "要経過観察")
    latest.checkup_results.create!(item_name: "HbA1c", value: 5.6, unit: "%", judgement: "正常")
    appointments.create!(title: "年次健診", scheduled_at: 3.days.from_now.change(hour: 11), institution_name: "デモ健診センター")
  end

  # ゲストのログアウト時に、同じ目印で作ったアカウントとデータをすべて削除する
  def end_guest_session!
    return unless guest? && guest_token.present?

    User.guests.where(guest_token: guest_token).find_each(&:destroy)
  end

  # ゲストが見るとき、実際のユーザーの個人情報は伏せて表示する(念のための二重の安全策)
  def email_for(viewer)
    return email unless viewer.guest? && !guest?

    "#{email.first(2)}***"
  end

  def name_for(viewer)
    return name unless viewer.guest? && !guest?

    "#{name.first(1)}***"
  end
end
