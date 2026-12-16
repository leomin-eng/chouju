require "rails_helper"

RSpec.describe "ゲストの安全対策", type: :request do
  let!(:real_user) { create(:user, name: "山田太郎", email: "real_user@gmail.com") }

  describe "ゲスト管理者としてログインしているとき" do
    before { sign_in User.guest_admin }

    it "一覧で本物のユーザーの名前とメールが伏せて表示される" do
      get admin_users_path
      expect(response.body).not_to include("real_user@gmail.com")
      expect(response.body).not_to include("山田太郎")
      expect(response.body).to include("re***")
    end

    it "詳細で本物のユーザーの名前とメールが伏せて表示される" do
      get admin_user_path(real_user)
      expect(response.body).not_to include("real_user@gmail.com")
      expect(response.body).not_to include("山田太郎")
    end

    it "編集画面は開けず、一覧に戻される" do
      get edit_admin_user_path(real_user)
      expect(response).to redirect_to(admin_users_path)
    end

    it "ユーザーを更新できない" do
      patch admin_user_path(real_user), params: { user: { name: "変更後" } }
      expect(response).to redirect_to(admin_users_path)
      expect(real_user.reload.name).to eq "山田太郎"
    end

    it "ユーザーを削除できない" do
      expect { delete admin_user_path(real_user) }.not_to change(User, :count)
      expect(response).to redirect_to(admin_users_path)
    end
  end

  describe "本物の管理者としてログインしているとき" do
    let(:admin) { create(:user, admin: true) }

    before { sign_in admin }

    it "本物のユーザーのメールがそのまま表示される" do
      get admin_users_path
      expect(response.body).to include("real_user@gmail.com")
    end

    it "ゲストのアカウントは削除できない" do
      guest = User.guest
      expect { delete admin_user_path(guest) }.not_to change(User, :count)
      expect(response).to redirect_to(admin_users_path)
    end

    it "ゲストのアカウントは更新できない" do
      guest = User.guest
      patch admin_user_path(guest), params: { user: { name: "変更後" } }
      expect(guest.reload.name).to eq "ゲストユーザー"
    end
  end
end
