class UserAvatarSerializer < ActiveModel::Serializer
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

  attributes :id,
             :username,
             :created_at,
             :avatar_url

  def avatar_url
    if object.avatar.attached?
      rails_blob_url(object.avatar, only_path: false)
    elsif object.respond_to?(:avatar_url)
      object.avatar_url
    end
  end
end
