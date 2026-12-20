class CheckupResult < ApplicationRecord
  JUDGEMENTS = %w[正常 要経過観察 要再検査 要精密検査].freeze
  # DB(decimal(8,2))の上限に合わせる
  MAX_VALUE = 999_999.99

  belongs_to :medical_checkup

  validates :item_name, presence: true, length: { maximum: 50 }
  validates :value, presence: true,
                    numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: MAX_VALUE },
                    allow_nil: false
  validates :unit, length: { maximum: 20 }
  validates :judgement, inclusion: { in: JUDGEMENTS }, allow_blank: true

  # 単位の表記ゆれ(大文字小文字・空白)をそろえた比較用のキー。単位が空なら nil(比較できない)。
  def unit_key
    unit.to_s.gsub(/\s+/, "").downcase.presence
  end

  def unit_known?
    unit_key.present?
  end

  # 同じ単位の値だけを系列にまとめる。単位が不明な値は、比較せず別に返す。単位の換算はしない。
  def self.split_by_unit(results)
    known, unknown = results.partition(&:unit_known?)
    [ known.group_by(&:unit_key), unknown ]
  end
end
