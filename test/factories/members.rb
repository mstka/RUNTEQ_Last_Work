FactoryBot.define do
  factory :member do
    sequence(:slack_user_id) { |n| format("UTEST%05d", n) }
    sequence(:name) { |n| "メンバー#{n}" }
  end
end
