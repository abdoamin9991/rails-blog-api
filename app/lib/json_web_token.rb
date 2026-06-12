class JsonWebToken
  SECRET = Rails.application.secret_key_base

  def self.encode(payload, exp: 24.hours.from_now)
    payload[:exp] = exp.to_i
    JWT.encode(payload, SECRET)
  end

  def self.decode(token)
    return nil if token.nil?
    JWT.decode(token, SECRET)[0].with_indifferent_access
  rescue JWT::DecodeError, JWT::ExpiredSignature
    nil
  end
end