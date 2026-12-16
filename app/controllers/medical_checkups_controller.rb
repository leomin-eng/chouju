class MedicalCheckupsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_medical_checkup, only: %i[show edit update destroy]

  def index
        @medical_checkups = current_user.medical_checkups.includes(:checkup_results).recent_first.page(params[:page]).per(10)
  end

  def show
    @checkup_results = @medical_checkup.checkup_results.order(:id)
  end

  def new
    @medical_checkup = current_user.medical_checkups.build(checkup_date: Date.current)
  end

  def create
    @medical_checkup = current_user.medical_checkups.build(medical_checkup_params)
    if @medical_checkup.save
      redirect_to @medical_checkup, notice: "健診情報を登録しました。"
    else
      render :new, status: :unprocessable_content
    end
  end

  def edit
  end

  def update
    if @medical_checkup.update(medical_checkup_params)
      redirect_to @medical_checkup, notice: "健診情報を更新しました。"
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @medical_checkup.destroy
    redirect_to medical_checkups_path, notice: "健診情報を削除しました。", status: :see_other
  end

  private

  def set_medical_checkup
    @medical_checkup = current_user.medical_checkups.find(params[:id])
  end

  def medical_checkup_params
    params.require(:medical_checkup).permit(:checkup_date, :institution_name, :notes)
  end
end
