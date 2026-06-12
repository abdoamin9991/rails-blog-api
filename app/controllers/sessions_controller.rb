class SessionsController < ApplicationController
  def create
    user = User.find_by(email: params[:email])
    if user && user.authenticate(params[:password])
      token = JsonWebToken.encode({ user_id: user.id })
      render json: { token: }, status: :ok
    else
      render json: { error: 'invalid credentials' }, status: :unauthorized
    end
  end
end