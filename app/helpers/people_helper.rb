module PeopleHelper
  def member_options
    @member_options ||= Member.by_name.pluck(:name, :id)
  end

  def names_or_none(members)
    members.any? ? members.map(&:name).join("、") : "なし"
  end

  def author_label(document)
    document.author&.name || "未記録"
  end

  # 外部のURLは、httpとhttpsのときだけリンクにする
  def external_link(label, url)
    return label unless Document.web_url?(url)

    link_to label, url, target: "_blank", rel: "noopener noreferrer"
  end
end
