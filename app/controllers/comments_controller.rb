class CommentsController < ApplicationController
  before_action :authenticate_request
  before_action :set_post

  def index
    render json: @post.comments
  end

  def create
    comment = @post.comments.build(comment_params.merge(user: current_user))
    if comment.save
      render json: comment, status: :created
    else
      render json: { errors: comment.errors.full_messages }, status: :unprocessable_content
    end
  end

  private

  def set_post
    @post = Post.find(params[:post_id])
  end

  def comment_params
    params.require(:comment).permit(:body)
  end
end