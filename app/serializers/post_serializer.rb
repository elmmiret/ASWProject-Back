class PostSerializer < ActiveModel::Serializer
  include Rails.application.routes.url_helpers

  # --- ENVIRONMENT-AWARE HOST RESOLUTION ---
  # This method is called internally by rails_blob_url to get the host context.
  def default_url_options
    # Check the current environment to ensure the correct host is provided.
    if Rails.env.production?
      # Use the production domain you configured.
      { host: "https://asw-project-fc3u.onrender.com" }
    else
      # Use the standard development host.
      { host: "http://localhost:3000" }
    end
  end

  attributes :id, :title, :content, :score, :comments_count,
    :created_at, :updated_at, :url, :image_url,
    :community_id, :community_name, :community_title, :is_saved

  belongs_to :user, serializer: UserSerializer

  has_many :top_level_comments, serializer: CommentSerializer

  def image_url
    if object.image.attached?
      rails_blob_url(object.image, only_path: false)
    end
  end

  def comments_count
    object.comments_count
  end

  def community_id
    object.community_id if object.community
  end

  def community_name
    object.community.name if object.community
  end

  def community_title
    object.community.title if object.community
  end

  def is_saved
    # --- ADD THIS LOG LINE TO DEBUG ---
    Rails.logger.info "SERIALIZER DEBUG: Scope is #{scope.class} (ID: #{scope&.id})"

    return false if scope.nil?
    Save.exists?(user_id: scope.id, post_id: object.id)
  end
end
