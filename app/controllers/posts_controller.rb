class PostsController < ApplicationController
  before_action :authenticate_request
  before_action :set_post, only: %w[show update destroy]

  def index
    render json: @current_user.posts
  end

  def show
    render json: @post
  end

  def create
    post = @current_user.posts.build(post_params)
    if post.save
      render json: post, status: :created
    else
      render json: { errors: post.errors.full_messages }, status: :unprocessable_content
    end
  end

  def update
    if @post.update(post_params)
      render json: @post, status: :ok
    else
      render json: { errors: @post.errors.full_messages }, status: :unprocessable_content
    end
  end

  def destroy
    @post.destroy
    head :no_content
  end

  private

  def set_post
    @post = @current_user.posts.find(params[:id])
  end

  def post_params
    params.expect(post: [:title, :body])
  end
end