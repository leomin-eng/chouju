require "rails_helper"

RSpec.describe "アカウント編集画面の削除ボタン", type: :request do
  it "管理者には削除ボタンを出さず、理由を表示する" do
    sign_in create(:user, admin: true)

    get edit_user_registration_path

    expect(response.body).to include("管理者アカウントは削除できません。")
    expect(response.body).not_to include(">アカウント削除</button>")
  end

  it "一般利用者には削除ボタンを表示する" do
    sign_in create(:user)

    get edit_user_registration_path

    expect(response.body).to include(">アカウント削除</button>")
    expect(response.body).not_to include("管理者アカウントは削除できません。")
  end
end
