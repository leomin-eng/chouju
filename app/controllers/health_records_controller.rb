class HealthRecordsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_health_record, only: %i[show edit update destroy]

  def index
    @health_records = current_user.health_records.recent_first.page(params[:page]).per(10)
  end

  def show
  end

  def new
    @health_record = current_user.health_records.build(recorded_at: Time.current.change(sec: 0))
  end

  def create
    @health_record = current_user.health_records.build(health_record_params)
    if @health_record.save
      redirect_to @health_record, notice: "健康記録を登録しました。"
    else
      render :new, status: :unprocessable_content
    end
  end

  def edit
  end

  def update
    if @health_record.update(health_record_params)
      redirect_to @health_record, notice: "健康記録を更新しました。"
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @health_record.destroy
    redirect_to health_records_path, notice: "健康記録を削除しました。", status: :see_other
  end

  private

  def set_health_record
    @health_record = current_user.health_records.find(params[:id])
  end

  def health_record_params
    params.require(:health_record).permit(
      :height, :weight, :body_fat_percentage,
      :blood_pressure_systolic, :blood_pressure_diastolic,
      :sleep_hours, :recorded_at
    )
  end
end
