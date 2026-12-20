module Users
  class SessionsController < Devise::SessionsController
    # ゲストがログアウトしたら、そのセッションで作ったアカウントとデータを削除する
    def destroy
      guest_user = current_user if current_user&.guest?
      super { guest_user&.end_guest_session! }
    end
  end
end
