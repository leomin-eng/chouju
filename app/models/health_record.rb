class HealthRecord < ApplicationRecord
  MEASUREMENT_FIELDS = %i[
    height weight body_fat_percentage
    blood_pressure_systolic blood_pressure_diastolic sleep_hours
  ].freeze

  belongs_to :user

  validates :recorded_at, presence: true
  validates :height, numericality: { in: 50..250 }, allow_nil: true
  validates :weight, numericality: { in: 10..300 }, allow_nil: true
  validates :body_fat_percentage, numericality: { in: 1..70 }, allow_nil: true
  validates :blood_pressure_systolic, numericality: { only_integer: true, in: 50..250 }, allow_nil: true
  validates :blood_pressure_diastolic, numericality: { only_integer: true, in: 30..150 }, allow_nil: true
  validates :sleep_hours, numericality: { in: 0..24 }, allow_nil: true
  validate :recorded_at_not_in_future
  validate :diastolic_not_greater_than_systolic
  validate :at_least_one_measurement

  scope :recent_first, -> { order(recorded_at: :desc, id: :desc) }

  private

  def recorded_at_not_in_future
    errors.add(:recorded_at, :future) if recorded_at.present? && recorded_at > Time.current
  end

  def diastolic_not_greater_than_systolic
    return if blood_pressure_systolic.blank? || blood_pressure_diastolic.blank?

    errors.add(:blood_pressure_diastolic, :greater_than_systolic) if blood_pressure_diastolic > blood_pressure_systolic
  end

  def at_least_one_measurement
    errors.add(:base, :no_measurement) if MEASUREMENT_FIELDS.all? { |field| self[field].blank? }
  end
end
