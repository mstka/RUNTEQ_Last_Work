module AuthenticationHelper
  def log_in_as(user, password: "password123")
    post login_path, params: { session: { slack_user_id: user.member.slack_user_id, password: password } }
  end
end
