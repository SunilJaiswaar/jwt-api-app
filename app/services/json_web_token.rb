# app/services/json_web_token.rb
module JsonWebToken
  ALGORITHM = 'HS256'
  module_function

  def secret
    ENV.fetch('JWT_SECRET') { Rails.application.credentials.jwt_secret }
  end

  # payload — a Hash
  def encode(payload, exp:)
    payload = payload.dup
    payload[:exp] = exp.to_i
    JWT.encode(payload, secret, ALGORITHM)
  end

  def decode(token)
    decoded_array = JWT.decode(token, secret, true, algorithm: ALGORITHM)
    decoded_array[0].with_indifferent_access
  rescue JWT::ExpiredSignature => e
    raise e
  rescue JWT::DecodeError => e
    raise e
  end
end
