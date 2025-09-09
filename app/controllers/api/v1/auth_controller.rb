module Api
  module V1
    class AuthController < ApplicationController
      skip_before_action :authenticate_request, only: [:login, :register, :refresh]

      def register
        user = User.new(register_params)
        if user.save
          access_token = generate_access_token(user)
          raw_refresh, _rec = RefreshToken.generate_for(user, expires_in: refresh_expiry)
          render json: { message: "Welcome #{user.email}", access_token:, refresh_token: raw_refresh }, status: :created
        else
          render json: { errors: user.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def login
        user = User.find_by(email: params[:email]&.downcase)
        if user&.authenticate(params[:password])
          access_token = generate_access_token(user)
          raw_refresh, _rec = RefreshToken.generate_for(user, expires_in: refresh_expiry)
          render json: { message: "Welcome #{user.email}", access_token:, refresh_token: raw_refresh }, status: :ok
        else
          render json: { error: 'Invalid credentials' }, status: :unauthorized
        end
      end

      # rotate refresh token
      def refresh
        provided = params[:refresh_token]
        render json: { error: 'Missing refresh_token' }, status: :bad_request and return unless provided

        digest = Digest::SHA256.hexdigest(provided)
        rec = RefreshToken.find_by(token_digest: digest)

        if rec && rec.matches_raw?(provided)
          user = rec.user
          # rotate
          raw_new, new_rec = RefreshToken.generate_for(user, expires_in: refresh_expiry)
          rec.revoke!(replaced_by: new_rec.token_digest)

          access_token = generate_access_token(user)
          render json: { access_token:, refresh_token: raw_new }, status: :ok
        else
          render json: { error: 'Invalid or expired refresh token' }, status: :unauthorized
        end
      end

      private

      def register_params
        params.permit(:name, :email, :password, :password_confirmation)
      end

      def access_expiry
        Integer(ENV.fetch('ACCESS_TOKEN_EXPIRE_MINUTES', '15')).minutes.from_now
      end

      def refresh_expiry
        Integer(ENV.fetch('REFRESH_TOKEN_EXPIRE_DAYS', '7')).days
      end

      def generate_access_token(user)
        JsonWebToken.encode({ user_id: user.id }, exp: access_expiry)
      end
    end
  end
end
