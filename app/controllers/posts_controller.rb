class PostsController < ApplicationController
  before_action :authenticate_request

  def index
    render json: @current_user.posts
  end
end