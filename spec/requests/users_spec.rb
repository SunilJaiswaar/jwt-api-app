RSpec.describe "Users API", type: :request do
  let!(:user) { create(:user, password: 'password') }
  let(:login_headers) do
    post '/api/v1/auth/login', params: { email: user.email, password: 'password' }.to_json, headers: { "CONTENT_TYPE" => "application/json" }
    body = JSON.parse(response.body)
    { "Authorization" => "Bearer #{body['access_token']}", "CONTENT_TYPE" => "application/json" }
  end

  it "shows current user" do
    get '/api/v1/users/me', headers: login_headers
    expect(response).to have_http_status(:ok)
  end

  it "updates user" do
    patch '/api/v1/users', params: { name: "New" }.to_json, headers: login_headers
    expect(response).to have_http_status(:ok)
    expect(JSON.parse(response.body)['name']).to eq('New')
  end

  it "destroys user" do
    delete '/api/v1/users', headers: login_headers
    expect(response).to have_http_status(:no_content)
    expect(User.exists?(user.id)).to be false
  end
end
