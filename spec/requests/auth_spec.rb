require 'rails_helper'

RSpec.describe "Auth API", type: :request do
  let(:headers) { { "CONTENT_TYPE" => "application/json" } }

  describe "POST /api/v1/auth/register" do
    it "registers user and returns tokens" do
      post '/api/v1/auth/register', params: { name: "A", email: "a@example.com", password: "password", password_confirmation: "password" }.to_json, headers: headers
      expect(response).to have_http_status(:created)
      body = JSON.parse(response.body)
      expect(body['access_token']).to be_present
      expect(body['refresh_token']).to be_present
      expect(body['message']).to match(/Welcome/)
    end
  end

  describe "POST /api/v1/auth/login" do
    let!(:user) { create(:user, password: 'password') }
    it "logs in and returns tokens" do
      post '/api/v1/auth/login', params: { email: user.email, password: 'password' }.to_json, headers: headers
      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body['access_token']).to be_present
      expect(body['refresh_token']).to be_present
      expect(body['message']).to include(user.email)
    end
  end

  describe "POST /api/v1/auth/refresh" do
    let!(:user) { create(:user, password: 'password') }
    it "rotates refresh token and returns new access token" do
      # login -> get refresh
      post '/api/v1/auth/login', params: { email: user.email, password: 'password' }.to_json, headers: headers
      body = JSON.parse(response.body)
      old_refresh = body['refresh_token']

      # call refresh
      post '/api/v1/auth/refresh', params: { refresh_token: old_refresh }.to_json, headers: headers
      expect(response).to have_http_status(:ok)
      body2 = JSON.parse(response.body)
      expect(body2['access_token']).to be_present
      expect(body2['refresh_token']).to be_present
      expect(body2['refresh_token']).not_to eq(old_refresh)

      # old token should be revoked in DB
      old_digest = Digest::SHA256.hexdigest(old_refresh)
      old_record = RefreshToken.find_by(token_digest: old_digest)
      expect(old_record.reload.revoked).to be true
    end
  end
end
