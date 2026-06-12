class ApplicationController < ActionController::API
  attr_reader :current_user

  def authenticate_request
    header = request.headers['Authorization']
    token = header&.split(' ')&.last
    payload = JsonWebToken.decode(token)
    @current_user = payload && User.find_by(id: payload[:user_id])
    render json: { error: 'unauthorized' }, status: :unauthorized unless @current_user
  end
end
