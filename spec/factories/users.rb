FactoryBot.define do
  factory :user do
    sequence(:username) { |n| "user#{n}" }
    sequence(:email) { |n| "user#{n}@example.com" }
    full_name { "Test User" }
    password { "password123" }
    bio { "Test bio" }
    api_key { SecureRandom.hex(20) }

    trait :with_posts do
      after(:create) do |user|
        create_list(:post, 3, user: user)
      end
    end

    trait :with_comments do
      after(:create) do |user|
        create_list(:comment, 2, user: user)
      end
    end
  end
end
