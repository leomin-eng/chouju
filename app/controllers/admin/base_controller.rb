module Admin
  class BaseController < ApplicationController
    before_action :authenticate_user!
    before_action :require_admin!

    private

    def require_admin!
      return if current_user.admin?

      redirect_to root_path, alert: "管理者のみ利用できます。"
    end

    # ゲストの管理者には、ゲストアカウントのデータだけを見せる(実ユーザーの健康情報を公開しない)
    def visible_to_admin(scope)
      return scope unless current_user.guest?

      scope.joins(:user).where(users: { email: [ User::GUEST_EMAIL, User::GUEST_ADMIN_EMAIL ] })
    end

    def reject_guest_delete
      return unless current_user.guest?

      redirect_to admin_users_path, alert: "ゲストアカウントでは削除できません。"
    end
  end
end
