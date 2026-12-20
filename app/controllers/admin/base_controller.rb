module Admin
  class BaseController < ApplicationController
    before_action :authenticate_user!
    before_action :require_admin!

    private

    def require_admin!
      return if current_user.admin?

      redirect_to root_path, alert: "管理者のみ利用できます。"
    end

    # 管理画面で扱えるユーザー: ゲスト管理者は自分のセッションのユーザーだけ、本物の管理者はゲスト以外
    def visible_users
      return User.regular unless current_user.guest?

      User.guests.where(guest_token: current_user.guest_token)
    end

    def visible_to_admin(scope)
      scope.where(user_id: visible_users.select(:id))
    end

    def reject_guest_delete
      return unless current_user.guest?

      redirect_to admin_users_path, alert: "ゲストアカウントでは削除できません。"
    end
  end
end
