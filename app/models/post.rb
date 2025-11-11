class Post < ApplicationRecord
  has_many :comments, dependent: :destroy
  belongs_to :user, counter_cache: true
  has_one_attached :image
  has_many :votes, as: :votable, dependent: :destroy
  belongs_to :community

  def image_as_thumnail
    image.variant(resize_to_limit: [ 120, 120 ]).processed
  end
end
