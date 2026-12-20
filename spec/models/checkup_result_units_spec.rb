require "rails_helper"

RSpec.describe CheckupResult, "の単位の扱い", type: :model do
  def build_result(unit, value = 100)
    build(:checkup_result, unit: unit, value: value)
  end

  describe "#unit_key" do
    it "大文字小文字と空白の違いは同じ単位として扱う" do
      expect(build_result("mg/dL").unit_key).to eq build_result(" mg/dl ").unit_key
    end

    it "異なる単位は別のキーになる" do
      expect(build_result("mg/dL").unit_key).not_to eq build_result("mmol/L").unit_key
    end

    it "単位が nil・空・空白だけなら比較できない(nil)" do
      [ nil, "", "  " ].each do |unit|
        result = build_result(unit)
        expect(result.unit_key).to be_nil
        expect(result.unit_known?).to be false
      end
    end
  end

  describe ".split_by_unit" do
    it "同じ単位ごとにまとめ、単位不明は別にする。元の単位は書き換えない" do
      a = build_result("mg/dL")
      b = build_result("mg/dl")
      c = build_result("mmol/L")
      d = build_result("")
      known, unknown = CheckupResult.split_by_unit([ a, b, c, d ])
      expect(known.keys).to contain_exactly("mg/dl", "mmol/l")
      expect(known["mg/dl"]).to eq [ a, b ]
      expect(known["mmol/l"]).to eq [ c ]
      expect(unknown).to eq [ d ]
      expect(b.unit).to eq "mg/dl"
      expect(d.unit).to eq ""
    end
  end

  describe "値の下限・上限" do
    it "0 と 上限ちょうど(999999.99)は有効" do
      expect(build_result("mg/dL", 0)).to be_valid
      expect(build_result("mg/dL", CheckupResult::MAX_VALUE)).to be_valid
    end

    it "上限を超える値とマイナスは無効" do
      expect(build_result("mg/dL", 1_000_000)).not_to be_valid
      expect(build_result("mg/dL", -0.01)).not_to be_valid
    end

    it "上限ちょうどの値をDBに保存できる" do
      saved = create(:checkup_result, value: CheckupResult::MAX_VALUE)
      expect(saved.reload.value).to eq BigDecimal("999999.99")
    end
  end
end
