class Comment < ApplicationRecord
  validates :content, presence: true

  # Add associations here later (e.g., belongs_to :post, belongs_to :user)
  belongs_to :post, counter_cache: true

  belongs_to :user, counter_cache: true

  has_many :votes, as: :votable, dependent: :destroy

  belongs_to :parent, class_name: "Comment", optional: true
  has_many :comment_saves, dependent: :destroy

  # A comment can have many children (replies)
  has_many :replies, class_name: "Comment", foreign_key: :parent_id, dependent: :destroy

  # Scope to easily fetch only top-level comments
  scope :top_level, -> { where(parent_id: nil) }

  scope :subscribed_by_user, ->(user) do
    # Only run if a user is provided and has subscriptions
    return all unless user&.subscribed_communities&.exists?

    # 1. Join Comments to Posts (via the :post association)
    # 2. Filter the resulting posts where the community_id is in the user's subscribed list
    joins(:post)
      .where(posts: { community_id: user.subscribed_communities.select(:id) })
  end
end
