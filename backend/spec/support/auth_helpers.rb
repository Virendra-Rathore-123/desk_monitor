module AuthHelpers
  def login_headers(admin, password: "password123")
    post "/api/v1/auth/login", params: {
      admin: { email: admin.email, password: password }
    }
    expect(response).to have_http_status(:ok), "Login failed: #{response.body}"
    token = JSON.parse(response.body).fetch("token")
    { "HTTP_AUTHORIZATION" => "Bearer #{token}" }
  end
end

RSpec.configure do |config|
  config.include AuthHelpers, type: :request
end
