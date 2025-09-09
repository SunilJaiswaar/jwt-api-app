module Api
  module V1
    class UsersController < ApplicationController
      def show
        render json: current_user
      end

      def update
        if current_user.update(user_update_params)
          render json: current_user, status: :ok
        else
          render json: { errors: current_user.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def destroy
        # revoke all refresh tokens
        current_user.refresh_tokens.update_all(revoked: true)
        current_user.destroy
        head :no_content
      end

      private

      def user_update_params
        params.permit(:name, :email, :password, :password_confirmation)
      end
    end
  end
end
