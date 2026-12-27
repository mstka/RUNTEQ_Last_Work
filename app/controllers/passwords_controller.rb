class PasswordsController < ApplicationController
  before_action :require_login

  def edit; end

  def update
    if current_user.update(password_params)
      redirect_to mypage_path, notice: "パスワードを変更しました"
    else
      render :edit, status: :unprocessable_content
    end
  end

  private

  # 元のパスワードの確認や必須チェックを、項目を省いた送信ですり抜けられないようにする
  # （has_secure_passwordは、password_challengeがnilだと確認を省き、passwordが空文字だと変更を無視する）
  def password_params
    values = params.expect(user: %i[password_challenge password password_confirmation])

    {
      password_challenge: values[:password_challenge].to_s,
      password: values[:password].presence,
      password_confirmation: values[:password_confirmation].to_s
    }
  end
end
