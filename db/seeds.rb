# 開発環境で画面を確認するための、架空のデータと利用者
if Rails.env.development?
  SampleTeam.load!

  member = Member.find_or_create_by!(slack_user_id: "USAMPLEADMIN") { |record| record.name = "開発用の管理職" }
  User.find_or_create_by!(member: member) do |user|
    user.password = "password123"
  end
end
