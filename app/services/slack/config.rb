# Slack連携の設定。秘密情報はすべて環境変数で管理する
module Slack::Config
  module_function

  def signing_secret = ENV["SLACK_SIGNING_SECRET"].presence

  def bot_token = ENV["SLACK_BOT_TOKEN"].presence

  def team_id = ENV["SLACK_TEAM_ID"].presence

  def channel_id = ENV["SLACK_CHANNEL_ID"].presence
end
