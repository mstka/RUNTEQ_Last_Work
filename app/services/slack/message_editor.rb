# Slackでの編集を反映する。変わった分だけを反映し、管理職が訂正した内容を消さない
class Slack::MessageEditor
  def initialize(resolver: Slack::MemberResolver.new)
    @resolver = resolver
  end

  def call(operation)
    if (question = Question.find_by(slack_channel_id: operation["channel_id"], slack_message_ts: operation["ts"]))
      edit_question(question, operation)
    elsif (answer = Slack::AnswerFinder.call(operation))
      edit_answer(answer, operation)
    end
  end

  private

  def edit_question(question, operation)
    question.question_assignees.joins(:member).where(members: { slack_user_id: operation["removed_mentions"] }).destroy_all
    added = operation["added_mentions"].filter_map { |id| @resolver.call(id) }.uniq - [ question.asker ]
    added.each { |member| question.question_assignees.find_or_create_by!(member: member) }
    question.update!(content: plain_text(operation["text"])) if operation.key?("text")
  end

  def plain_text(raw)
    text = Slack::MessageText.new(raw)
    text.to_plain(text.mentions.index_with { |id| @resolver.call(id)&.name }.compact)
  end

  def edit_answer(answer, operation)
    linker = Slack::DocumentLinker.new(answer)
    linker.remove(operation["removed_urls"])
    linker.add(operation["added_urls"])
  end
end
