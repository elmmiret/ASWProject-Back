# app/controllers/home_controller.rb

class CommentController < ApplicationController
  before_action :set_comments, only: [ :index ]

  def new
    @comments = Comment.new
  end

  def create
  end
  private

  def set_comments
    @comments = Comments.all.order(created_at: :desc)

    # Safety Check: If the table is empty, initialize to an empty array.
    # We only do this if the Post model loaded successfully.
    if @comments.nil?
        @comments = []
    end
  end

  def comments_param
    params.require(:comments).permit(:user, :content)
  end
end
