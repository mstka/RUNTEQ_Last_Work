class SessionsController < ApplicationController
  # パスワードの総当たりを防ぐ
  rate_limit to: 10, within: 3.minutes, only: :create,
             with: -> { redirect_to login_path, alert: "ログインの試行回数が多すぎます。しばらく待ってからお試しください" }

  def new; end

  def create
    credentials = params.expect(session: %i[slack_user_id password])
    user = User.find_by_slack_user_id(credentials[:slack_user_id])

    if user&.authenticate(credentials[:password])
      log_in(user)
      redirect_to dashboard_path, notice: "ログインしました"
    else
      @slack_user_id = credentials[:slack_user_id]
      flash.now[:alert] = "SlackユーザーIDまたはパスワードが正しくありません"
      render :new, status: :unprocessable_content
    end
  end

  def destroy
    log_out
    redirect_to root_path, notice: "ログアウトしました", status: :see_other
  end
end
