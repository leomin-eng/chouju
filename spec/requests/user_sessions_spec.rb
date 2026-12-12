require "rails_helper"

RSpec.describe "ログイン・ログアウト", type: :request do
  let!(:user) { create(:user, email: "login@example.com", password: "password123") }

  describe "POST /users/sign_in" do
    it "正しい情報ならログインして、健康記録一覧へ移動する" do
      post user_session_path, params: { user: { email: "login@example.com", password: "password123" } }
      expect(response).to redirect_to(health_records_path)
      get edit_user_registration_path
      expect(response).to have_http_status(:ok)
    end

    it "パスワードが違うとログインできず、エラーが表示される" do
      post user_session_path, params: { user: { email: "login@example.com", password: "wrongpass" } }
      expect(response.body).to include("Eメールまたはパスワードが違います")
      get edit_user_registration_path
      expect(response).to redirect_to(new_user_session_path)
    end

    it "登録されていないメールアドレスではログインできない" do
      post user_session_path, params: { user: { email: "nobody@example.com", password: "password123" } }
      expect(response.body).to include("Eメールまたはパスワードが違います")
    end
  end

  describe "DELETE /users/sign_out" do
    it "ログアウトするとトップページへ移動し、保護された画面に入れなくなる" do
      sign_in user
      delete destroy_user_session_path
      expect(response).to redirect_to(root_path)
      get edit_user_registration_path
      expect(response).to redirect_to(new_user_session_path)
    end
  end
end
