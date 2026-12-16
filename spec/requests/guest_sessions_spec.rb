require "rails_helper"

RSpec.describe "ゲストログイン", type: :request do
  describe "一般ユーザーのゲストログイン" do
    it "ログインして、健康記録一覧へ移動する" do
      post guest_sign_in_path

      expect(response).to redirect_to(health_records_path)
      follow_redirect!
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("ゲストユーザーとしてログインしました。")
    end

    it "2回目以降は、ゲストユーザーが増えない" do
      post guest_sign_in_path

      expect { post guest_sign_in_path }.not_to change(User, :count)
    end

    it "管理画面には入れない" do
      post guest_sign_in_path

      get admin_users_path

      expect(response).not_to have_http_status(:ok)
    end
  end

  describe "管理者のゲストログイン" do
    it "ログインして、管理画面へ移動する" do
      post guest_admin_sign_in_path

      expect(response).to redirect_to(admin_users_path)
      follow_redirect!
      expect(response).to have_http_status(:ok)
    end

    it "ゲスト管理者は管理者である" do
      expect(User.guest_admin).to be_admin
      expect(User.guest_admin).to be_guest
    end
  end

  describe "ゲストのパスワード" do
    it "決まったパスワードでは、ログインできない" do
      user = User.guest

      expect(user.valid_password?("password123")).to be(false)
    end
  end
end
