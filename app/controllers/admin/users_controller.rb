module Admin
  class UsersController < BaseController
    before_action :set_user, only: %i[show edit update destroy]
    before_action :reject_guest_operation, only: %i[edit update destroy]
    def index
      @users = visible_users.order(:id)
    end

    def show; end

    def edit; end

    def update
      if @user.update(user_params)
        redirect_to admin_user_path(@user), notice: "ユーザー情報を更新しました。"
      else
        render :edit, status: :unprocessable_content
      end
    end

    def destroy
      if @user == current_user
        redirect_to admin_users_path, alert: "自分自身は削除できません。"
      else
        @user.destroy
        redirect_to admin_users_path, notice: "ユーザーを削除しました。"
      end
    end

    private

    def set_user
      @user = visible_users.find(params[:id])
    end

    def reject_guest_operation
    return unless current_user.guest? || @user.guest?

    redirect_to admin_users_path, alert: "ゲストアカウントに関する変更・削除はできません。"
    end

    def user_params
      params.require(:user).permit(:name, :email)
    end
  end
end
