class ApplicationController < ActionController::API
  include ErrorHandling
  attr_reader :current_user

  rescue_from ActiveRecord::RecordNotFound do
    render json: { error: 'not found' }, status: :not_found
  end

  def authenticate_request
    header = request.headers['Authorization']
    token = header&.split(' ')&.last
    payload = JsonWebToken.decode(token)
    @current_user = payload && User.find_by(id: payload[:user_id])
    render_error(['unauthorized'], :unauthorized) unless @current_user
  end
end
