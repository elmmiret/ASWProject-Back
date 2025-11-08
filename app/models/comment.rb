class Comment < ApplicationRecord
  # Add associations here later (e.g., belongs_to :post, belongs_to :user)
  belongs_to :post, counter_cache: true

  belongs_to :user, counter_cache: true
end
