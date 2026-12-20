require "rails_helper"

RSpec.describe "ゲストの安全対策", type: :request do
  let!(:real_user) { create(:user, name: "山田太郎", email: "yamada.real@example.com") }

  describe "ゲスト管理者としてログインしているとき" do
    let(:guest_admin) { User.create_guest_admin! }
    let(:demo_user) { User.guests.find_by!(guest_token: guest_admin.guest_token, admin: false) }

    before { sign_in guest_admin }

    it "一覧には、自分のセッションのデモユーザーだけが出て、本物のユーザーは出ない" do
      get admin_users_path
      expect(response.body).to include(demo_user.name)
      expect(response.body).not_to include("山田太郎")
      expect(response.body).not_to include("yamada.real@example.com")
    end

    it "本物のユーザーの詳細は、見られない" do
      get admin_user_path(real_user)
      expect(response).to have_http_status(:not_found)
    end

    it "ほかのゲストのユーザーの詳細は、見られない" do
      other = User.create_guest!
      get admin_user_path(other)
      expect(response).to have_http_status(:not_found)
    end

    it "デモユーザーの詳細には、編集・削除の操作が表示されない" do
      get admin_user_path(demo_user)
      expect(response).to have_http_status(:ok)
      expect(response.body).not_to include(%(href="#{edit_admin_user_path(demo_user)}"))
      expect(response.body).not_to include(%(action="#{admin_user_path(demo_user)}"))
    end

    it "編集画面は開けず、一覧に戻される" do
      get edit_admin_user_path(demo_user)
      expect(response).to redirect_to(admin_users_path)
    end

    it "ユーザーを更新できない" do
      patch admin_user_path(demo_user), params: { user: { name: "変更" } }
      expect(response).to redirect_to(admin_users_path)
      expect(demo_user.reload.name).not_to eq "変更"
    end

    it "ユーザーを削除できない" do
      demo_user
      expect { delete admin_user_path(demo_user) }.not_to change(User, :count)
      expect(response).to redirect_to(admin_users_path)
    end
  end

  describe "本物の管理者としてログインしているとき" do
    let(:guest) { User.create_guest! }

    before { sign_in create(:user, admin: true) }

    it "一覧にゲストは出ない" do
      guest
      get admin_users_path
      expect(response.body).not_to include(guest.email)
    end

    it "ゲストのアカウントの詳細は、見られない" do
      get admin_user_path(guest)
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "ゲストが、Devise標準のアカウント変更を使おうとしたとき" do
    let!(:guest) { User.create_guest! }

    before { sign_in guest }

    it "編集画面は開けず、アカウント詳細へ戻される" do
      get edit_user_registration_path
      expect(response).to redirect_to(account_path)
    end

    it "アカウントを削除できない" do
      expect { delete user_registration_path }.not_to change(User, :count)
      expect(response).to redirect_to(account_path)
    end
  end

  describe "ゲストのアカウント詳細" do
    it "編集のリンクが表示されない" do
      sign_in User.create_guest!
      get account_path
      expect(response).to have_http_status(:ok)
      expect(response.body).not_to include(%(href="#{edit_account_path}"))
    end
  end
end
