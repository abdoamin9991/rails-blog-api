class PostsController < ApplicationController
  before_action :authenticate_request
  before_action :set_post, only: %w[show update destroy]

  def index
    render json: Pagination.call(@current_user.posts.includes(:tags), params)
  end

  def show
    render json: @post
  end

  def create
    post = @current_user.posts.build(post_params)
    ActiveRecord::Base.transaction do
      post.tags = build_tags
      post.save!
    end
    render json: post, status: :created
  rescue ActiveRecord::RecordInvalid
    render json: { errors: post&.errors&.full_messages }, status: :unprocessable_content

  end

  def update
    @post.update!(post_params)
    @post.tags = build_tags
    render json: @post, status: :ok
  rescue ActiveRecord::RecordInvalid
    render json: { errors: @post.errors.full_messages }, status: :unprocessable_content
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

  def set_post
    @post = @current_user.posts.find(params[:id])
  end

  def post_params
    params.expect(post: [:title, :body])
  end
end