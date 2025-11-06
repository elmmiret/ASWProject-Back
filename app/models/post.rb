class Post < ApplicationRecord
  belongs_to :community
  belongs_to :user, counter_cache: true
end
