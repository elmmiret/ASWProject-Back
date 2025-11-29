FactoryBot.define do
  factory :comment do
    content { "This is a test comment." }
    score { 0 }
    association :user
    association :post

    trait :reply do
      association :parent, factory: :comment
    end

    trait :with_replies do
      after(:create) do |comment|
        create_list(:comment, 2, parent: comment, post: comment.post)
      end
    end
  end
end
