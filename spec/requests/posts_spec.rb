require 'rails_helper'

RSpec.describe 'GET /posts', type: :request do
  #   no header -> 401
  it 'returns 401 for missing header auth' do
    get '/posts'
    expect(response).to have_http_status(:unauthorized)
  end
  # garbage token -> 401
  it 'returns 401 for garbage header token' do
    get '/posts', headers: { 'Authorization' => 'Bearer abc' }
    expect(response).to have_http_status(:unauthorized)
  end
  # valid token -> 200 and only user posts
  it 'returns 200 and user posts' do
    u1 = User.create!(email: 'a@b.com', password: 'password123')
    u1.posts.create!(title: 'Hello', body: 'World')
    u2 = User.create!(email: 'c@d.com', password: 'password123')
    u2.posts.create!(title: 'Hello 2', body: 'World 2')

    get '/posts', headers: {
      'Authorization' => "Bearer #{JsonWebToken.encode({ user_id: u1.id })}"
    }
    expect(response).to have_http_status(:ok)
    titles = JSON.parse(response.body).map { |p| p['title'] }
    expect(titles).to include('Hello')
    expect(titles).not_to include('Hello 2')
  end
end