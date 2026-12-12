require "rails_helper"

RSpec.describe "Home", type: :request do
  describe "GET /" do
    before { get root_path }

    it "トップページが表示される" do
      expect(response).to have_http_status(:ok)
    end

    it "サービス名とキャッチコピーが表示される" do
      expect(response.body).to include("ChouJu")
      expect(response.body).to include("健康寿命を延ばして人生長く楽しもう")
    end

    it "主要3機能の説明が表示される" do
      expect(response.body).to include("健康記録")
      expect(response.body).to include("受診計画")
      expect(response.body).to include("健診情報")
    end

    it "ヘッダーとフッターが表示される" do
      expect(response.body).to include("site-header")
      expect(response.body).to include("site-footer")
    end
  end

  describe "ヘッダーのナビゲーション" do
    it "未ログインなら、ログインとアカウント登録のリンクが表示される" do
      get root_path
      expect(response.body).to include("ログイン")
      expect(response.body).to include("アカウント登録")
      expect(response.body).not_to include("ログアウト")
    end

    it "ログイン済みなら、ユーザー名とログアウトが表示される" do
      sign_in create(:user, name: "山田太郎")
      get root_path
      expect(response.body).to include("山田太郎さん")
      expect(response.body).to include("ログアウト")
      expect(response.body).not_to include("アカウント登録")
    end
  end
end
