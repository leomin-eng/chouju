require "rails_helper"

RSpec.describe "アクセス制限", type: :request do
  describe "GET /users/edit" do
    it "未ログインならログイン画面へ移動する" do
      get edit_user_registration_path
      expect(response).to redirect_to(new_user_session_path)
    end

    it "ログイン済みなら表示できる" do
      sign_in create(:user)
      get edit_user_registration_path
      expect(response).to have_http_status(:ok)
    end
  end
end
