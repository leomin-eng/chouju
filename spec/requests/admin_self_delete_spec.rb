require "rails_helper"

RSpec.describe "アカウント削除の許可・禁止", type: :request do
  it "管理者本人はDevise標準のアカウント削除でも削除できず、データが残る" do
    admin = create(:user, admin: true)
    record = create(:health_record, user: admin)
    sign_in admin

    delete user_registration_path

    expect(response).to redirect_to(account_path)
    expect(User.exists?(admin.id)).to be true
    expect(HealthRecord.exists?(record.id)).to be true
  end

  it "一般利用者は自分のアカウントを削除でき、従属データも削除される" do
    user = create(:user)
    record = create(:health_record, user: user)
    sign_in user

    delete user_registration_path

    expect(User.exists?(user.id)).to be false
    expect(HealthRecord.exists?(record.id)).to be false
  end

  it "管理画面でも管理者本人は削除できない" do
    admin = create(:user, admin: true)
    sign_in admin

    delete admin_user_path(admin)

    expect(User.exists?(admin.id)).to be true
  end
end
