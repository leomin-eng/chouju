class CheckupResult < ApplicationRecord
  JUDGEMENTS = %w[正常 要経過観察 要再検査 要精密検査].freeze

  belongs_to :medical_checkup

  validates :item_name, presence: true, length: { maximum: 50 }
  validates :value, presence: true,
                    numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 99_999_999 },
                    allow_nil: false
  validates :unit, length: { maximum: 20 }
  validates :judgement, inclusion: { in: JUDGEMENTS }, allow_blank: true
end
