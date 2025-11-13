class CommentSave < ApplicationRecord
  # A comment save record belongs to a user
  belongs_to :user

  # A comment save record belongs to a post (optional, but in your schema)
  belongs_to :post

  # A comment save record belongs to a comment
  belongs_to :comment

  # Add validation to ensure a user only saves a comment once (matches the unique index)
  validates :user_id, uniqueness: { scope: :comment_id }
end
