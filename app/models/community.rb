class Community < ApplicationRecord
    has_many :subscriptions, dependent: :destroy
    has_many :subscribers, through: :subscriptions, source: :user

    has_many :posts, dependent: :destroy # a community has * posts

    validates :name, presence: true, uniqueness: true
end
