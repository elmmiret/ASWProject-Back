FactoryBot.define do
  factory :community do
    sequence(:name) { |n| "community#{n}" }
    sequence(:title) { |n| "Community Title #{n}" }
    association :user
  end
end
