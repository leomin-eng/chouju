require "rails_helper"

RSpec.describe CheckupResult, "単位の厳密な比較" do
  def key(unit)
    described_class.new(unit: unit).unit_key
  end

  it "合意できる同値表記(mg/dL と mg/dl)は同じ単位として扱う" do
    expect(key("mg/dl")).to eq key("mg/dL")
  end

  it "異なる単位(mg/dL と mmol/L)は別の単位のままにする" do
    expect(key("mg/dL")).not_to eq key("mmol/L")
  end

  it "大文字小文字で意味が変わる単位(mmol/L と Mmol/L、mg と Mg)は同じにしない" do
    expect(key("mmol/L")).not_to eq key("Mmol/L")
    expect(key("mg")).not_to eq key("Mg")
  end

  it "未入力・空白・不明を示す単位は比較不能(nil)にする" do
    [ nil, "", "  ", "不明", "-", "－", "unknown", "N/A" ].each do |unit|
      expect(key(unit)).to be_nil, "単位 #{unit.inspect} が比較不能になっていない"
    end
  end

  it "不明な単位でも元の記録の単位は変更しない" do
    result = described_class.new(unit: "不明")
    result.unit_key
    expect(result.unit).to eq "不明"
  end

  it "系列分けでは、意味が違う単位を混ぜず、不明な単位は別枠に返す" do
    results = [ "mg/dL", "mg/dl", "Mg/dL", "不明", "" ].map { |u| described_class.new(unit: u) }
    known, unknown = described_class.split_by_unit(results)

    expect(known.keys).to contain_exactly("mg/dL", "Mg/dL")
    expect(known["mg/dL"].size).to eq 2
    expect(unknown.size).to eq 2
  end
end
