FactoryBot.define do
  factory :post do
    sequence(:title) { |n| "Test Post #{n}" }
    content { "This is a test post content." }
    score { 0 }
    comments_count { 0 }
    association :user
    association :community

    trait :with_comments do
      after(:create) do |post|
        create_list(:comment, 3, post: post)
      end
    end

    trait :with_url do
      url { "https://example.com/article" }
    end
  end
end
