require "rails_helper"

RSpec.describe User, type: :model do
  describe "バリデーション" do
    it "名前、メール、パスワードがあれば有効である" do
      expect(build(:user)).to be_valid
    end

    it "名前がなければ無効である" do
      user = build(:user, name: nil)
      user.valid?
      expect(user.errors[:name]).to be_present
    end

    it "名前が256文字以上なら無効である" do
      user = build(:user, name: "あ" * 256)
      expect(user).to be_invalid
    end

    it "メールアドレスがなければ無効である" do
      user = build(:user, email: nil)
      expect(user).to be_invalid
    end

    it "メールアドレスが重複していたら無効である" do
      create(:user, email: "dup@example.com")
      user = build(:user, email: "dup@example.com")
      expect(user).to be_invalid
    end

    it "パスワードがなければ無効である" do
      user = build(:user, password: nil)
      expect(user).to be_invalid
    end
  end

  describe "管理者権限" do
    it "初期値では管理者ではない" do
      expect(User.new.admin).to be false
    end

    it "作成したユーザーは管理者ではない" do
      expect(create(:user).admin).to be false
    end
  end
end
