require "rails_helper"

RSpec.describe "管理者ユーザー管理", type: :request do
  let(:admin) { create(:user, admin: true) }
  let(:general) { create(:user) }
  let!(:target) { create(:user, name: "対象ユーザー") }

  describe "未ログイン" do
    it "一覧はログイン画面へ移動する" do
      get admin_users_path
      expect(response).to redirect_to(new_user_session_path)
    end

    it "更新も削除もできない" do
      patch admin_user_path(target), params: { user: { name: "変更" } }
      expect(response).to redirect_to(new_user_session_path)
      expect { delete admin_user_path(target) }.not_to change(User, :count)
    end
  end

  describe "一般ユーザー" do
    before { sign_in general }

    it "一覧はトップへ戻される" do
      get admin_users_path
      expect(response).to redirect_to(root_path)
    end

    it "詳細・編集も見られない" do
      get admin_user_path(target)
      expect(response).to redirect_to(root_path)
      get edit_admin_user_path(target)
      expect(response).to redirect_to(root_path)
    end

    it "更新できない" do
      patch admin_user_path(target), params: { user: { name: "変更" } }
      expect(target.reload.name).to eq "対象ユーザー"
    end

    it "削除できない" do
      expect { delete admin_user_path(target) }.not_to change(User, :count)
    end
  end

  describe "管理者" do
    before { sign_in admin }

    it "一覧を表示できる" do
      get admin_users_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("対象ユーザー")
    end

    it "パスワードの情報は表示されない" do
      get admin_user_path(target)
      expect(response.body).not_to include(target.encrypted_password)
    end

    it "編集画面を表示できる" do
      get edit_admin_user_path(target)
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("ユーザー編集", "更新", "詳細へ戻る")
    end

    it "名前を更新できる" do
      patch admin_user_path(target), params: { user: { name: "新しい名前" } }
      expect(response).to redirect_to(admin_user_path(target))
      expect(target.reload.name).to eq "新しい名前"
    end

    it "権限(admin)は変更できない" do
      patch admin_user_path(target), params: { user: { admin: true } }
      expect(target.reload.admin).to be false
    end

    it "不正な値では更新できない" do
      patch admin_user_path(target), params: { user: { name: "" } }
      expect(response).to have_http_status(:unprocessable_content)
    end

    it "ユーザーを削除できる" do
      expect { delete admin_user_path(target) }.to change(User, :count).by(-1)
    end

    it "自分自身は削除できない" do
      expect { delete admin_user_path(admin) }.not_to change(User, :count)
    end
  end

  describe "ログイン後の移動先" do
    it "管理者は管理画面へ移動する" do
      create(:user, email: "a@example.com", password: "password123", admin: true)
      post user_session_path, params: { user: { email: "a@example.com", password: "password123" } }
      expect(response).to redirect_to(admin_users_path)
    end

    it "一般ユーザーは健康記録一覧へ移動する" do
      create(:user, email: "g@example.com", password: "password123")
      post user_session_path, params: { user: { email: "g@example.com", password: "password123" } }
      expect(response).to redirect_to(health_records_path)
    end
  end
end
