class GuestSessionsController < ApplicationController
  def create
    sign_in_as(User.create_guest!, "ゲストユーザーとしてログインしました。")
  end

  def create_admin
    sign_in_as(User.create_guest_admin!, "ゲスト管理者としてログインしました。")
  end

  private

  def sign_in_as(user, message)
    sign_in(user)
    redirect_to after_sign_in_path_for(user), notice: message
  end
end
