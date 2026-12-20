module Admin
  class AppointmentsController < BaseController
    before_action :reject_guest_delete, only: :destroy
    before_action :set_appointment, only: %i[show destroy]

    def index
      @appointments = visible_to_admin(Appointment.includes(:user)).order(scheduled_at: :desc, id: :desc).page(params[:page])
    end

    def show
    end

    def destroy
      @appointment.destroy
      redirect_to admin_appointments_path, notice: "受診予定を削除しました。", status: :see_other
    end

    private

    def set_appointment
      @appointment = visible_to_admin(Appointment).find(params[:id])
    end
  end
end
