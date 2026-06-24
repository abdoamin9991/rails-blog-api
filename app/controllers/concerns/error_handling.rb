module ErrorHandling
  extend ActiveSupport::Concern

  included do
    rescue_from ActiveRecord::RecordNotFound do
      render_error(['Resource not found'], :not_found)
    end
    rescue_from ActiveRecord::RecordInvalid do |e|
      render_error(e.record.errors.full_messages, :unprocessable_content)
    end
    rescue_from ActionController::ParameterMissing do |e|
      render_error([e.message], :bad_request)
    end
  end

  private

  def render_error(messages, status)
    render json: { errors: messages }, status: status
  end

end