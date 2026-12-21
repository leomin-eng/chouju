module Users
  class RegistrationsController < Devise::RegistrationsController
    before_action :reject_guest, only: %i[edit update destroy]
    before_action :reject_admin_destroy, only: :destroy

    private

    def reject_guest
      return unless current_user&.guest?

      redirect_to account_path, alert: "ゲストアカウントの情報は変更できません。"
    end
    def reject_admin_destroy
      return unless current_user&.admin?

      redirect_to account_path, alert: "管理者アカウントは削除できません。"
    end
  end
end
