# Slackは応答が遅れると同じイベントを再送するため、受信済みのイベントIDを覚えておく
class Slack::EventDeduplicator
  EXPIRES_IN = 1.day

  def initialize(event_id)
    @key = "slack_event/#{event_id}"
  end

  # 初めてのイベントのときだけブロックを実行する。
  # 失敗したら記録を消し、Slackからの再送で処理できるようにする
  def once
    return unless Rails.cache.write(@key, true, unless_exist: true, expires_in: EXPIRES_IN)

    begin
      yield
    rescue StandardError
      Rails.cache.delete(@key)
      raise
    end
  end
end
