class Post < ApplicationRecord
  has_many :comments, dependent: :destroy
  belongs_to :user, counter_cache: true
  belongs_to :community
end
