# app/controllers/posts_controller.rb
class PostsController < ApplicationController
  before_action :set_post, only: [ :show, :destroy, :upvote, :downvote, :edit, :update ]
  before_action :authenticate_user!, except: %i[ show comments_index ]
  before_action :authorize_user!, only: [ :edit, :update, :destroy ]

  def new
    @post = current_user.posts.new
  end

  def show
    # @post is set by set_post. This will render
    # app/views/home/show.html.erb (which you may need to create)
    # or redirect to the post's comments page if that is your design.
    # For now, let's redirect to the comments page, which is your
    # current way of viewing a single post's details.
    redirect_to post_comments_path(@post)
  end

  def create
    @post = current_user.posts.new(post_params)

    # Setting temporary mock values
    @post.score = 0
    @post.comments_count = 0

    if @post.save
      redirect_to root_path, notice: "Publicación '#{@post.title}' creada con éxito!"
    else
      render "posts/new", status: :unprocessable_entity
    end
  end

  def edit
    # @post is already set by set_post and authorized by authorize_user!
    # Renders app/views/posts/edit.html.erb
  end

  def update
  if @post.update(post_params)
    # Redirect to the post's comment page or the home page
    redirect_to post_comments_path(@post), notice: "Publicación actualizada con éxito."
  else
    # Show the edit form again with validation errors
    render :edit, status: :unprocessable_entity
  end
  end

  # NEW ACTION: Handles the comments list view
  def comments_index
    @post = Post.find(params[:post_id])

    base_scope = @post.comments.top_level.includes(:user, :replies)
    @comments = apply_comment_sorting(base_scope, default_sort: "new")

    @new_comment = @post.comments.new(parent_id: params[:parent_id])

  rescue ActiveRecord::RecordNotFound
    redirect_to root_path, alert: "Publicación no encontrada."
  end

  def destroy
    return_path = params[:return_to].presence || root_path
    @post.destroy
    redirect_to return_path, notice: "Publicación eliminada con éxito."
  end

  def upvote
    handle_vote(@post, 1)
  end

  def downvote
    handle_vote(@post, -1)
  end

  private
  def set_post
    @post = Post.find(params[:id])
  end

  def authorize_user!
    unless @post.user == current_user
      # Redirect to the post page or root path with an error
      redirect_to post_comments_path(@post), alert: "No estás autorizado para editar esta publicación."
    end
  end

  # Generic voting logic for any votable item
  def handle_vote(votable, new_value)
    vote = votable.votes.find_by(user: current_user)

    if vote
      if vote.value == new_value # Case 1: Already voted in this direction (UNDO)
        vote.destroy
        # Update score manually: subtract the removed value (e.g., 1 or -1)
        votable.decrement!(:score, new_value)
        flash[:notice] = "Voto eliminado con éxito."
      else # Case 2: Voted in the opposite direction (FLIP)
        # Update score: calculate difference (e.g., 1 - (-1) = 2) or (-1 - 1 = -2)
        votable.increment!(:score, new_value - vote.value)
        vote.update!(value: new_value)
        flash[:notice] = "Voto cambiado con éxito."
      end
    else # Case 3: No previous vote (CREATE)
      votable.votes.create!(user: current_user, value: new_value)
      # Update score manually: add the new value
      votable.increment!(:score, new_value)
      flash[:notice] = "Voto emitido con éxito."
    end

    # Redirect back to the page the user came from
    redirect_back fallback_location: root_path, notice: flash[:notice]
  rescue StandardError => e
    redirect_back fallback_location: root_path, alert: "Error al votar: #{e.message}"
  end

  def post_params
    params.require(:post).permit(:title, :community_id, :content, :url, :image)
  end
end
