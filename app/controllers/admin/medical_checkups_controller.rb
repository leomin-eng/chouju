module Admin
  class MedicalCheckupsController < BaseController
    before_action :reject_guest_delete, only: :destroy
    before_action :set_medical_checkup, only: %i[show destroy]

    def index
      @medical_checkups = visible_to_admin(MedicalCheckup.includes(:user)).order(checkup_date: :desc, id: :desc).page(params[:page])
    end

    def show
    end

    def destroy
      @medical_checkup.destroy
      redirect_to admin_medical_checkups_path, notice: "健診情報を削除しました。", status: :see_other
    end

    private

    def set_medical_checkup
      @medical_checkup = visible_to_admin(MedicalCheckup).find(params[:id])
    end
  end
end
