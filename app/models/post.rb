class Post < ApplicationRecord
  has_many :comments, dependent: :destroy
  has_many :top_level_comments, -> { where(parent_id: nil) },
           class_name: "Comment"
  belongs_to :user, counter_cache: true
  has_one_attached :image
  has_many :votes, as: :votable, dependent: :destroy
  belongs_to :community

  has_many :saves, dependent: :destroy
  has_many :comment_saves, dependent: :destroy

  def image_as_thumnail
    image.variant(resize_to_limit: [ 120, 120 ]).processed
  end

  MAX_WIDTH = 800

  def display_image
    # Check if the image is attached.
    return unless image.attached?

    # Active Storage Variant definition:
    # 1. Resize the image.
    # 2. Add 'resize_to_limit' which performs the check:
    #    - If the original width is > 800, it resizes it down.
    #    - If the original width is <= 800, it does nothing.
    image.variant(resize_to_limit: [ MAX_WIDTH, nil ]).processed
  end

  validates :url,
    allow_blank: true,
    uri: {
      # We ensure the URL is absolute and uses a web protocol
      format: {
        with: %w[http https],
        message: "must be a complete URL starting with http:// or https://"
      },
      allow_nil: false
    }
end
