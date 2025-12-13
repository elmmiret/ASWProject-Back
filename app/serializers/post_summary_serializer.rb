# app/serializers/post_summary_serializer.rb
class PostSummarySerializer < ActiveModel::Serializer
  include Rails.application.routes.url_helpers

  # --- ENVIRONMENT-AWARE HOST RESOLUTION ---
  # This method is called internally by rails_blob_url to get the host context.
  def default_url_options
    # Check the current environment to ensure the correct host is provided.
    if Rails.env.production?
      # Use the production domain you configured.
      { host: "https://projecte-asw.onrender.com" }
    else
      # Use the standard development host.
      { host: "http://localhost:3000" }
    end
  end

  attributes :id, :title, :content, :score, :comments_count,
    :created_at, :updated_at, :url, :image_url,
    :community_id, :community_name, :community_title

  belongs_to :user, serializer: UserAvatarSerializer # Minimal user info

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
end
