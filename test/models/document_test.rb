require "test_helper"

class DocumentTest < ActiveSupport::TestCase
  test "回答から資料を、資料から回答を取得できる" do
    document = create(:document)
    answer = create(:answer, documents: [ document ])

    assert_equal [ document ], answer.reload.documents
    assert_equal [ answer ], document.reload.answers
  end

  test "同じURLの資料は重複して作れない" do
    document = create(:document)
    duplicate = build(:document, url: document.url)

    assert duplicate.invalid?
    assert_raises(ActiveRecord::RecordNotUnique) { duplicate.save!(validate: false) }
  end

  test "作成者とURLは空でもよく、URLが空の資料は複数作れる" do
    2.times { assert create(:document, author: nil, url: "").url.nil? }
  end

  test "資料名は必須" do
    assert build(:document, title: " ").invalid?
  end

  test "httpとhttps以外のURLは登録できない" do
    [ "javascript:alert(1)", "ftp://example.com/a", "example.com", "https://" ].each do |url|
      assert build(:document, url: url).invalid?, url
    end
    assert build(:document, url: "http://example.com/a?b=1").valid?
  end
end
