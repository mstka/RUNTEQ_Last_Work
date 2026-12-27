# Slackの投稿の識別子（例: 1700000000.123456）は、投稿日時を兼ねている
module Slack::Timestamp
  module_function

  def to_time(ts)
    Time.zone.at(ts.to_r)
  end
end
