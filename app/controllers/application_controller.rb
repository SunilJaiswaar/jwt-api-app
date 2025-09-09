class ApplicationController < ActionController::API
	before_action :authenticate_request

  attr_reader :current_user

  private

  def authenticate_request
    header = request.headers['Authorization']
    token = header&.split(' ')&.last
    render_unauthorized('Missing token') and return unless token

    begin
      decoded = JsonWebToken.decode(token)
      @current_user = User.find(decoded['user_id'])
    rescue JWT::ExpiredSignature
      render_unauthorized('Access token expired')
    rescue JWT::DecodeError
      render_unauthorized('Invalid token')
    end
  end

  def render_unauthorized(msg = 'Not authorized')
    render json: { error: msg }, status: :unauthorized
  end
end
