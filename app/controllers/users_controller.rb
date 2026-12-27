class UsersController < ApplicationController
  def new
    @registration = UserRegistration.new
  end

  def create
    @registration = UserRegistration.new(registration_params)

    if @registration.save
      log_in(@registration.user)
      redirect_to dashboard_path, notice: "登録しました"
    else
      render :new, status: :unprocessable_content
    end
  end

  private

  def registration_params
    params.expect(user_registration: %i[name slack_user_id password password_confirmation])
  end
end
