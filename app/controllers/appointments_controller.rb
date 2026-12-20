class AppointmentsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_appointment, only: %i[show edit update destroy]

  def index
    @appointments = current_user.appointments.upcoming_first.page(params[:page])
  end

  def calendar
    @month = parse_month(params[:month])
    @appointments = current_user.appointments.in_month(@month).upcoming_first
    @appointments_by_date = @appointments.group_by { |appointment| appointment.scheduled_at.to_date }
  end

  def show
  end

  def new
    @appointment = current_user.appointments.build(scheduled_at: 1.day.from_now.change(min: 0, sec: 0))
  end

  def create
    @appointment = current_user.appointments.build(appointment_params)
    if @appointment.save
      redirect_to @appointment, notice: "受診予定を登録しました。"
    else
      render :new, status: :unprocessable_content
    end
  end

  def edit
  end

  def update
    if @appointment.update(appointment_params)
      redirect_to @appointment, notice: "受診予定を更新しました。"
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @appointment.destroy
    redirect_to appointments_path, notice: "受診予定を削除しました。", status: :see_other
  end

  private

  def set_appointment
    @appointment = current_user.appointments.find(params[:id])
  end

  def appointment_params
    params.require(:appointment).permit(:title, :scheduled_at, :institution_name, :status, :notes)
  end

  def parse_month(value)
    Date.strptime(value.to_s, "%Y-%m")
  rescue ArgumentError
    Date.current.beginning_of_month
  end
end
