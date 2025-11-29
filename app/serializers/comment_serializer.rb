class CommentSerializer < ActiveModel::Serializer
  attributes :id, :content, :created_at, :updated_at, :parent_id, :score

  belongs_to :user, serializer: UserSerializer

  has_many :replies, serializer: CommentSerializer
end
