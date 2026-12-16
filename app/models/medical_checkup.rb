class MedicalCheckup < ApplicationRecord
  belongs_to :user
  has_many :checkup_results, dependent: :destroy

  validates :checkup_date, presence: true
  validates :institution_name, presence: true, length: { maximum: 100 }
  validates :notes, length: { maximum: 1000 }
  validate :checkup_date_not_in_future

  scope :recent_first, -> { order(checkup_date: :desc, id: :desc) }

  private

  def checkup_date_not_in_future
    return if checkup_date.blank?

    errors.add(:checkup_date, :future) if checkup_date > Date.current
  end
end
