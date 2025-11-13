class Vote < ApplicationRecord
  belongs_to :user
  belongs_to :votable, polymorphic: true

  # Ensures value is either 1 (up) or -1 (down).
  validates :value, inclusion: { in: [ -1, 1 ] }
end
