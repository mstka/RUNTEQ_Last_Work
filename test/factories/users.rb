FactoryBot.define do
  factory :user do
    member
    password { "password123" }
    password_confirmation { password }
  end
end
