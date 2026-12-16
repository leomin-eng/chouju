require "rails_helper"

RSpec.describe "エラーページ", type: :request do
  # 本番と同じように、public/404.html を表示する設定にする
  before do
    env_config = Rails.application.env_config.merge(
      "action_dispatch.show_exceptions" => :all,
      "action_dispatch.show_detailed_exceptions" => false
    )
    allow(Rails.application).to receive(:env_config).and_return(env_config)
  end

  it "存在しないURLでは、404のページを表示する" do
    get "/this-page-does-not-exist"

    expect(response).to have_http_status(:not_found)
    expect(response.body).to include("ページが見つかりません")
  end
end
