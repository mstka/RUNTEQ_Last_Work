FactoryBot.define do
  factory :topic do
    sequence(:name) { |n| "話題#{n}" }
  end

  factory :question do
    asker factory: :member
    content { "教えてください" }
    slack_channel_id { "C0001" }
    sequence(:slack_message_ts) { |n| format("1700000000.%06d", n) }
    asked_at { Time.current }
  end

  factory :question_assignee do
    question
    member
  end

  factory :answer do
    question
    member
    sequence(:slack_message_ts) { |n| format("1700000001.%06d", n) }
    answered_at { Time.current }

    trait(:excluded) { is_excluded { true } }
  end

  factory :document do
    sequence(:title) { |n| "資料#{n}" }
    sequence(:url) { |n| "https://docs.example.com/#{n}" }
    author factory: :member

    trait(:author_unrecorded) { author { nil } }
  end
end
