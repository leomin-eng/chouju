require "rails_helper"

RSpec.describe CheckupResult, "unit_key の空白の扱い" do
  def key_of(unit)
    described_class.new(unit: unit).unit_key
  end

  it "単位の途中の空白は意味の違いとして残し、空白なしとは別キーになる" do
    expect(key_of("m s")).not_to eq(key_of("ms"))
  end

  it "前後の空白は無視して同じ単位として扱う" do
    expect(key_of("  mg/dL  ")).to eq("mg/dL")
    expect(key_of("　mg/dL　")).to eq("mg/dL")
  end

  it "途中の連続する空白は1つにまとめる" do
    expect(key_of("m   s")).to eq(key_of("m s"))
  end

  it "別名表の表記ゆれは同じ単位として扱う" do
    expect(key_of(" mg/dl ")).to eq("mg/dL")
  end

  it "不明マーカーと空欄は比較不能になる" do
    expect(key_of("不明")).to be_nil
    expect(key_of("   ")).to be_nil
    expect(key_of(nil)).to be_nil
  end
end
