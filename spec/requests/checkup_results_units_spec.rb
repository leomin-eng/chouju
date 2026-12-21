require "rails_helper"

RSpec.describe "検査結果の単位別表示", type: :request do
  let(:user) { create(:user) }
  let(:other_user) { create(:user) }
  let(:item) { "単位テスト項目" }

  before { sign_in user }

  def add_result(owner, date, value, unit)
    checkup = create(:medical_checkup, user: owner, checkup_date: date)
    create(:checkup_result, medical_checkup: checkup, item_name: item, value: value, unit: unit)
  end

  def show_item
    get checkup_results_path, params: { item_name: item }
    response.body
  end

  it "同じ単位の記録2件は1つの表に日付順で並ぶ" do
    add_result(user, Date.new(2026, 6, 10), 130.25, "mg/dL")
    add_result(user, Date.new(2026, 1, 10), 110.5, "mg/dL")
    body = show_item
    expect(body.scan('class="record-table"').size).to eq 1
    expect(body).to match(%r{単位[:：]mg/dL[(（]2件[)）]})
    expect(body.index("110.5")).to be < body.index("130.25")
    expect(body).not_to include("単位ごとに分けて")
  end

  it "単位が違う記録は同じ表に混ぜず、単位ごとの表に分ける" do
    add_result(user, Date.new(2026, 1, 10), 110.5, "mg/dL")
    add_result(user, Date.new(2026, 3, 10), 120.5, "mg/dL")
    add_result(user, Date.new(2026, 6, 10), 3.1, "mmol/L")
    body = show_item
    expect(body.scan('class="record-table"').size).to eq 2
    expect(body).to include("単位ごとに分けて表示しています")
    expect(body).to match(%r{単位[:：]mg/dL[(（]2件[)）]})
    expect(body).to match(%r{単位[:：]mmol/L[(（]1件[)）]})
  end

  it "単位が未入力の記録は別枠に表示し、元のデータは変えない" do
    add_result(user, Date.new(2026, 1, 10), 110.5, "mg/dL")
    unknown = add_result(user, Date.new(2026, 2, 10), 99.9, "")
    body = show_item
    expect(body.scan('class="record-table"').size).to eq 2
    expect(body).to match(/単位が未入力または不明のため比較できない記録[(（]1件[)）]/)
    expect(unknown.reload.unit).to eq ""
  end

  it "単位がすべて未入力でも表示できる(比較はしない)" do
    add_result(user, Date.new(2026, 1, 10), 110.5, "")
    body = show_item
    expect(response).to have_http_status(:ok)
    expect(body).to match(/単位が未入力または不明のため比較できない記録[(（]1件[)）]/)
    expect(body).not_to match(/単位[:：]/)
  end

  it "他のユーザーの記録は混ざらない" do
    add_result(user, Date.new(2026, 1, 10), 110.5, "mg/dL")
    add_result(other_user, Date.new(2026, 2, 10), 777.7, "mg/dL")
    body = show_item
    expect(body).not_to include("777.7")
    expect(body).to match(%r{単位[:：]mg/dL[(（]1件[)）]})
  end

  it "選んだ項目の記録が0件でも表示できる" do
    other = create(:medical_checkup, user: user)
    create(:checkup_result, medical_checkup: other, item_name: "別の項目")
    add_result(other_user, Date.new(2026, 2, 10), 777.7, "mg/dL")
    body = show_item
    expect(response).to have_http_status(:ok)
    expect(body).to include("この項目の検査結果はありません。")
    expect(body).not_to include("777.7")
  end
end
