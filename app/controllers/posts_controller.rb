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
    post.tags = build_tags
    if post.save
      render json: post_json(post), status: :created
    else
      render json: { errors: post.errors.full_messages }, status: :unprocessable_content
    end
  end

  def update
    @post.tags = build_tags
    if @post.update(post_params)
      render json: post_json(@post), status: :ok
    else
      render json: { errors: @post.errors.full_messages }, status: :unprocessable_content
    end
  end

  def destroy
    @post.destroy
    head :no_content
  end

  private

  def build_tags
    names = params.dig(:post, :tags) || []
    names.reject(&:blank?).map { |n| Tag.find_or_create_by(name: n&.downcase&.strip) }.uniq
  end

  def post_json(post)
    post.as_json.merge(tags: post.tags.map(&:name))
  end

  def set_post
    @post = @current_user.posts.find(params[:id])
  end

  def post_params
    params.expect(post: [:title, :body])
  end
end