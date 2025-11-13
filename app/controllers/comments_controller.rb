# app/controllers/home_controller.rb

class CommentsController < ApplicationController
  before_action :authenticate_user!, only: [ :create, :destroy, :edit, :update, :upvote, :downvote ]
  before_action :set_post, only: [ :create, :upvote, :downvote ]
  before_action :set_comment, only: [ :destroy, :upvote, :downvote, :edit, :update ]
  before_action :authorize_user!, only: [ :destroy, :edit, :update ]

  # def new
  # @post is already set. We initialize a new comment belonging to this post.
  # @comment = @post.comments.new
  # end

  def create
    @comment = @post.comments.new(comment_params.merge(user_id: current_user.id))

    if @comment.save
      # SUCCESS: Redirect back to the post's comment index page
      redirect_to post_comments_path(@post), notice: "Comment was successfully created."
    else
      # FAILURE: Must reload all variables needed by the posts/comments_index view to show the form/errors

      # Reload the comments list for the view
      @comments = @post.comments.all.order(created_at: :desc)

      # Explicitly render the comments list template
      render "posts/comments_index", status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @comment.update(comment_params)
      # Redirect to the post's comment page
      redirect_to post_comments_path(@comment.post), notice: "Tu comentario se actualizó con éxito."
    else
      # Show the edit form again with validation errors
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @post = @comment.post
    return_path = params[:return_to].presence || post_comments_path(@post)
    if @comment.user == current_user
      @comment.destroy!
      redirect_to return_path, notice: "Tu comentario se eliminó con éxito."
    else
      # 403 Forbidden or simply redirect with an error message
      redirect_to return_path, alert: "No estás autorizado para eliminar este comentario."
    end
  end

  def upvote
    handle_vote(@comment, 1)
  end

  def downvote
    handle_vote(@comment, -1)
  end

  private

  def set_post
    # Finds the post using the :post_id from the nested route params
    @post = Post.find(params[:post_id])
  rescue ActiveRecord::RecordNotFound
    # Handle case where post is not found
    redirect_to root_path, alert: "Publicación no encontrada."
  end

  def set_comment
    # Finds the comment globally using only the ID from the route
    @comment = Comment.find(params[:id])

  # We rely on @comment.post later for redirects/context
  rescue ActiveRecord::RecordNotFound
    # If the comment isn't found, we can't redirect to its post, so redirect to root
    redirect_to root_path, alert: "Comentario no encontrado."
  end

  def set_comments
    # Fetch all comments for the current post, ordered newest first
    @comments = @post.comments.all.order(created_at: :desc)
  end

  def authorize_user!
    unless @comment.user == current_user
      # Ensure you use @comment.post for redirection
      redirect_to post_comments_path(@comment.post), alert: "No estás autorizado para editar este comentario."
    end
  end

  def handle_vote(votable, new_value)
    vote = votable.votes.find_by(user: current_user)

    if vote
      if vote.value == new_value # Case 1: Already voted in this direction (UNDO)
        vote.destroy
        votable.decrement!(:score, new_value)
        flash[:notice] = "Voto eliminado."
      else # Case 2: Voted in the opposite direction (FLIP)
        votable.increment!(:score, new_value - vote.value)
        vote.update!(value: new_value)
        flash[:notice] = "Voto cambiado con éxito."
      end
    else # Case 3: No previous vote (CREATE)
      votable.votes.create!(user: current_user, value: new_value)
      votable.increment!(:score, new_value)
      flash[:notice] = "Voto emitido con éxito."
    end

    # REDIRECT: Redirect explicitly to the post's comments index page
    redirect_to post_comments_path(@post), notice: flash[:notice]
  rescue StandardError => e
    redirect_to post_comments_path(@post), alert: "Error al votar: #{e.message}"
  end

  def comment_params
    params.require(:comment).permit(:content, :parent_id)
  end
end
