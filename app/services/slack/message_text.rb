# Slack独自の記法で届く投稿の本文から、メンションと資料リンクを取り出し、読みやすい文章に直す
class Slack::MessageText
  MENTION = /<@([UW][A-Z0-9]+)(?:\|[^>]*)?>/
  # <URL> または <URL|表示名>
  LINK = /<(https?:\/\/[^|>\s]+)(?:\|[^>]*)?>/i
  # <#C0001|general>、<!here>、<mailto:a@example.com|a@example.com> など
  CHANNEL = /<#[A-Z0-9]+\|([^>]*)>/
  BROADCAST = /<!(here|channel|everyone)(?:\|[^>]*)?>/
  LABELED = /<[^|>]+\|([^>]+)>/

  def initialize(text)
    @text = text.to_s
  end

  def mentions
    @text.scan(MENTION).flatten.uniq
  end

  # Slackは & < > だけを文字参照に変換して送ってくる
  def urls
    @text.scan(LINK).flatten.map { |url| CGI.unescapeHTML(url) }
         .select { |url| url.length <= Document::URL_MAX_LENGTH && Document.web_url?(url) }.uniq
  end

  # names: { SlackのユーザーID => 氏名 }
  def to_plain(names = {})
    plain = @text.gsub(MENTION) { "@#{names.fetch($1, $1)}" }
                 .gsub(CHANNEL, '#\1').gsub(BROADCAST, '@\1').gsub(LABELED, '\1').gsub(LINK, '\1')
    CGI.unescapeHTML(plain).strip.presence
  end
end
