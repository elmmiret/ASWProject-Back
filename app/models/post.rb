class Post < ApplicationRecord
  # You can add model associations or validations here later.
  # For now, this is enough to resolve the NameError.
  has_many :comments, dependent: :destroy

  belongs_to :community
end
