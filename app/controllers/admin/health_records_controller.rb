module Admin
  class HealthRecordsController < BaseController
    before_action :reject_guest_delete, only: :destroy
    before_action :set_health_record, only: %i[show destroy]

    def index
      @health_records = visible_to_admin(HealthRecord.includes(:user)).recent_first.page(params[:page])
    end

    def show
    end

    def destroy
      @health_record.destroy
      redirect_to admin_health_records_path, notice: "健康記録を削除しました。", status: :see_other
    end

    private

    def set_health_record
      @health_record = visible_to_admin(HealthRecord).find(params[:id])
    end
  end
end
