require "rails_helper"

RSpec.describe "ユーザー登録", type: :request do
  let(:valid_params) do
    {
      user: {
        name: "テスト太郎",
        email: "taro@example.com",
        password: "password123",
        password_confirmation: "password123"
      }
    }
  end

  describe "POST /users" do
    context "有効な情報の場合" do
      it "ユーザーが作成され、健康記録一覧へ移動する" do
        expect { post user_registration_path, params: valid_params }
          .to change(User, :count).by(1)
        expect(response).to redirect_to(health_records_path)
      end

      it "登録後はログイン状態になる" do
        post user_registration_path, params: valid_params
        get edit_user_registration_path
        expect(response).to have_http_status(:ok)
      end
    end

    context "無効な情報の場合" do
      it "名前が空ならユーザーは作成されず、エラーが表示される" do
        invalid_params = valid_params.deep_merge(user: { name: "" })
        expect { post user_registration_path, params: invalid_params }
          .not_to change(User, :count)
        expect(response).to have_http_status(:unprocessable_content)
        expect(response.body).to include("名前を入力してください")
      end

      it "メールアドレスが重複していたらユーザーは作成されない" do
        create(:user, email: "taro@example.com")
        expect { post user_registration_path, params: valid_params }
          .not_to change(User, :count)
        expect(response).to have_http_status(:unprocessable_content)
      end

      it "確認用パスワードが違うとユーザーは作成されない" do
        invalid_params = valid_params.deep_merge(user: { password_confirmation: "different" })
        expect { post user_registration_path, params: invalid_params }
          .not_to change(User, :count)
        expect(response).to have_http_status(:unprocessable_content)
      end
    end

    context "管理者フラグを送った場合" do
      it "管理者として登録されない" do
        params = valid_params.deep_merge(user: { admin: true })
        post user_registration_path, params: params
        expect(User.find_by(email: "taro@example.com").admin).to be false
      end
    end
  end
end
