module Users
  class RegistrationsController < Devise::RegistrationsController
    before_action :reject_guest, only: %i[edit update destroy]

    private

    def reject_guest
      return unless current_user&.guest?

      redirect_to account_path, alert: "ゲストアカウントの情報は変更できません。"
    end
  end
end
