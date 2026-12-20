class Appointment < ApplicationRecord
  belongs_to :user

  enum :status, { planned: 0, completed: 1, cancelled: 2 }, default: :planned, validate: true

  validates :title, presence: true, length: { maximum: 100 }
  validates :scheduled_at, presence: true
  validates :institution_name, presence: true, length: { maximum: 100 }
  validates :notes, length: { maximum: 1000 }

  scope :upcoming_first, -> { order(scheduled_at: :asc, id: :asc) }
  scope :in_month, ->(date) { where(scheduled_at: date.beginning_of_month.beginning_of_day..date.end_of_month.end_of_day) }

  def status_text
    I18n.t("activerecord.attributes.appointment.statuses.#{status}")
  end
end
