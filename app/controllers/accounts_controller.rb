class AccountsController < ApplicationController
  before_action :authenticate_user!
  before_action :reject_guest, only: %i[edit update]

  def show
    @user = current_user
  end

  def edit
    @user = current_user
  end

  def update
    @user = User.find(current_user.id)
    if @user.update_with_password(account_params)
      redirect_to account_path, notice: "アカウント情報を更新しました。"
    else
      render :edit, status: :unprocessable_content
    end
  end

  private

  def account_params
    params.require(:user).permit(:name, :email, :current_password)
  end

  def reject_guest
    return unless current_user.guest?

    redirect_to account_path, alert: "ゲストアカウントの情報は変更できません。"
  end
end
