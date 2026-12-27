# SlackのユーザーIDからメンバーを探し、未登録なら氏名を取得して保存する
class Slack::MemberResolver
  def initialize(client: Slack::Client.new)
    @client = client
  end

  # Botの場合はnilを返す
  def call(slack_user_id)
    member = Member.find_by(slack_user_id: slack_user_id)
    return member if member && !name_missing?(member)

    info = @client.user_info(slack_user_id)
    return if info&.dig("is_bot")

    # 氏名を取得できなければ、IDを仮の氏名にして次の機会に取り直す
    name = name_from(info) || slack_user_id
    member ||= Member.find_or_create_by!(slack_user_id: slack_user_id) { |record| record.name = name }
    member.update!(name: name) if name_missing?(member) && member.name != name
    member
  end

  private

  def name_missing?(member)
    member.name == member.slack_user_id
  end

  def name_from(info)
    info && [ info["real_name"], info.dig("profile", "real_name"), info["name"] ].find(&:present?)
  end
end
