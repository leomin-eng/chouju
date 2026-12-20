require "rails_helper"

RSpec.describe "サーバーエラーページ", type: :request do
  before do
    env_config = Rails.application.env_config.merge(
      "action_dispatch.show_exceptions" => :all,
      "action_dispatch.show_detailed_exceptions" => false
    )
    allow(Rails.application).to receive(:env_config).and_return(env_config)
  end

  it "予期しないエラーでは、500のページを日本語で表示する" do
    allow_any_instance_of(HomeController).to receive(:index).and_raise(StandardError, "テスト用のエラー")

    get "/"

    expect(response).to have_http_status(:internal_server_error)
    expect(response.body).to include("エラーが発生しました")
    expect(response.body.scan("<html").size).to eq(1)
  end

  it "不正なトークンでは、422のページを日本語で表示する" do
    allow_any_instance_of(HomeController).to receive(:index).and_raise(ActionController::InvalidAuthenticityToken)

    get "/"

    expect(response).to have_http_status(:unprocessable_entity)
    expect(response.body).to include("操作を完了できませんでした")
  end
end
