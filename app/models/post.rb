class Post < ApplicationRecord
  has_many :comments, dependent: :destroy
  belongs_to :user, counter_cache: true
  belongs_to :community

  has_many :votes, as: :votable, dependent: :destroy
  belongs_to :community
end
