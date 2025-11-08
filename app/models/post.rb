class Post < ApplicationRecord
  has_many :comments, dependent: :destroy

  belongs_to :community

  has_one_attached :image
end
