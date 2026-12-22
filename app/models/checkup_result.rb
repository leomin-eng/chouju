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

  # 合意できる同値表記(表記ゆれだけの違い)。ここに載せた表記だけを同じ単位として扱う。
  UNIT_EQUIVALENTS = { "mg/dl" => "mg/dL", "g/dl" => "g/dL", "mmol/l" => "mmol/L" }.freeze
  # 単位が分からないと明示する値。未入力と同じく、比較不能として別にする。
  UNKNOWN_UNITS = %w[不明 - － ー ― − ? ？ unknown n/a].freeze

  # 比較用のキー。空白だけ除き、大文字小文字は区別する(mmol と Mmol など意味が変わる単位があるため)。
  # 未入力・不明の単位は nil(比較できない)。
  def unit_key
    normalized = unit.to_s.gsub(/[[:space:]]+/, " ").strip
    return nil if normalized.empty? || UNKNOWN_UNITS.include?(normalized.downcase)

    UNIT_EQUIVALENTS.fetch(normalized, normalized)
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
