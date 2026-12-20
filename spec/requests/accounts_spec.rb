require "rails_helper"

RSpec.describe "アカウント", type: :request do
  let!(:user) do
    create(:user, name: "山田太郎", email: "yamada@example.com",
                  password: "password123", password_confirmation: "password123")
  end

  describe "未ログインの場合" do
    it "詳細・編集はログイン画面へ移動する" do
      get account_path
      expect(response).to redirect_to(new_user_session_path)
      get edit_account_path
      expect(response).to redirect_to(new_user_session_path)
    end

    it "更新できない" do
      patch account_path, params: { user: { name: "変更", current_password: "password123" } }
      expect(response).to redirect_to(new_user_session_path)
      expect(user.reload.name).to eq "山田太郎"
    end
  end

  describe "ログイン中" do
    before { sign_in user }

    it "詳細に自分の名前とメールアドレスが表示される" do
      get account_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("山田太郎")
      expect(response.body).to include("yamada@example.com")
    end

    it "他のユーザーの情報は表示されない" do
      create(:user, name: "別の人", email: "other@example.com")
      get account_path
      expect(response.body).not_to include("別の人")
      expect(response.body).not_to include("other@example.com")
    end

    it "編集画面を表示できる" do
      get edit_account_path
      expect(response).to have_http_status(:ok)
    end

    it "現在のパスワードが正しければ、名前とメールアドレスを変更できる" do
      patch account_path, params: {
        user: { name: "山田次郎", email: "jiro@example.com", current_password: "password123" }
      }
      expect(response).to redirect_to(account_path)
      user.reload
      expect(user.name).to eq "山田次郎"
      expect(user.email).to eq "jiro@example.com"
    end

    it "名前が空なら更新できず、エラーが表示される" do
      patch account_path, params: { user: { name: "", current_password: "password123" } }
      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("を入力してください")
      expect(user.reload.name).to eq "山田太郎"
    end

    it "現在のパスワードが違うと更新できない" do
      patch account_path, params: { user: { name: "変更", current_password: "wrong-password" } }
      expect(response).to have_http_status(:unprocessable_content)
      expect(user.reload.name).to eq "山田太郎"
    end

    it "現在のパスワードが空だと更新できない" do
      patch account_path, params: { user: { name: "変更", current_password: "" } }
      expect(response).to have_http_status(:unprocessable_content)
      expect(user.reload.name).to eq "山田太郎"
    end

    it "他のユーザーと同じメールアドレスには変更できない" do
      create(:user, email: "taken@example.com")
      patch account_path, params: { user: { email: "taken@example.com", current_password: "password123" } }
      expect(response).to have_http_status(:unprocessable_content)
      expect(user.reload.email).to eq "yamada@example.com"
    end

    it "パスワードと管理者権限は、更新パラメータで変更できない" do
      patch account_path, params: {
        user: {
          name: "山田次郎", admin: true, password: "hacked-pass-123",
          password_confirmation: "hacked-pass-123", current_password: "password123"
        }
      }
      expect(response).to redirect_to(account_path)
      user.reload
      expect(user.name).to eq "山田次郎"
      expect(user.admin).to be false
      expect(user.valid_password?("password123")).to be true
    end

    it "ヘッダーに「アカウント」のリンクがある" do
      get health_records_path
      expect(response.body).to include(%(href="#{account_path}"))
    end
  end

  describe "ゲストの場合" do
    let(:guest) { User.create_guest! }

    before { sign_in guest }

    it "詳細は表示できる" do
      get account_path
      expect(response).to have_http_status(:ok)
    end

    it "編集画面は表示できず、詳細へ戻される" do
      get edit_account_path
      expect(response).to redirect_to(account_path)
      expect(flash[:alert]).to eq "ゲストアカウントの情報は変更できません。"
    end

    it "更新できない" do
      original_name = guest.name
      patch account_path, params: { user: { name: "変更", current_password: "x" } }
      expect(response).to redirect_to(account_path)
      expect(guest.reload.name).to eq original_name
    end
  end
end
