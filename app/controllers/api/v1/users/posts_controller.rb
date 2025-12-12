class Api::V1::Users::PostsController < Api::V1::BaseController
  rescue_from ActiveRecord::RecordNotFound, with: :not_found

  def index
    @user = User.find_by!(username: params[:user_username])
    @posts = @user.posts
    @posts = apply_post_sorting(@posts)
    render json: @posts.as_json(include: {
        user: { only: [ :username, :avatar_url ] },
        community: { only: [ :name, :title ] }
    }).to_json, status: :ok
  end

  def not_found(exception)
    resource_name = exception.model.underscore.humanize rescue "Resource"

    render json: { error: "#{resource_name} not found" }, status: :not_found
  end
end
