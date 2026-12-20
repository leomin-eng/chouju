class CheckupResultsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_medical_checkup, only: %i[new create edit update destroy]
  before_action :set_checkup_result, only: %i[edit update destroy]

  def index
    @item_names = current_user.checkup_results.distinct.order(:item_name).pluck(:item_name)
    @item_name = params[:item_name].presence
    return if @item_name.blank?

    @checkup_results = current_user.checkup_results
                                   .includes(:medical_checkup)
                                   .where(item_name: @item_name)
                                   .order("medical_checkups.checkup_date", "checkup_results.id")
    @unit_series, @unit_unknown = CheckupResult.split_by_unit(@checkup_results)
  end

  def new
    @checkup_result = @medical_checkup.checkup_results.build
  end

  def create
    @checkup_result = @medical_checkup.checkup_results.build(checkup_result_params)
    if @checkup_result.save
      redirect_to @medical_checkup, notice: "検査結果を追加しました。"
    else
      render :new, status: :unprocessable_content
    end
  end

  def edit
  end

  def update
    if @checkup_result.update(checkup_result_params)
      redirect_to @medical_checkup, notice: "検査結果を更新しました。"
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @checkup_result.destroy
    redirect_to @medical_checkup, notice: "検査結果を削除しました。", status: :see_other
  end

  private

  def set_medical_checkup
    @medical_checkup = current_user.medical_checkups.find(params[:medical_checkup_id])
  end

  def set_checkup_result
    @checkup_result = @medical_checkup.checkup_results.find(params[:id])
  end

  def checkup_result_params
    params.require(:checkup_result).permit(:item_name, :value, :unit, :judgement)
  end
end
