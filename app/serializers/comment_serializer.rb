class CommentSerializer < ActiveModel::Serializer
  attributes :id, :content, :created_at, :updated_at, :parent_id, :score, :post_id, :post_title,
    :community_id, :community_name, :community_title

  belongs_to :user, serializer: UserSerializer

  has_many :replies, serializer: CommentSerializer

  def post_id
    object.post_id
  end

  def post_title
    object.post.title if object.post
  end

  def community_id
    object.post.community_id if object.post && object.post.community
  end

  def community_name
    object.post.community.name if object.post && object.post.community
  end

  def community_title
    object.post.community.title if object.post && object.post.community
  end
end
