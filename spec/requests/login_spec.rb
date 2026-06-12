require 'rails_helper'

RSpec.describe 'POST /login', type: :request do
  # valid credentials => 200
  it 'returns 200 for valid credentials' do
    user = User.create!(email: 'a@b.com', password: 'password123')
    post '/login', params: { email: 'a@b.com', password: 'password123' }
    expect(response).to have_http_status(:ok)
    token = JSON.parse(response.body)['token']
    expect(JsonWebToken.decode(token)[:user_id]).to eq(user.id)
  end
  # wrong password => 401
  it 'returns 401 for invalid credentials' do
    User.create!(email: 'a@b.com', password: 'password123')
    post '/login', params: { email: 'a@b.com', password: 'wrong' }
    expect(response).to have_http_status(:unauthorized)
    expect(JSON.parse(response.body)['error']).to include('invalid credentials')
  end
  # unknown email => 401
  it 'returns 401 for unknown email' do
    post '/login', params: { email: 'a@b.com', password: 'wrong' }
    expect(response).to have_http_status(:unauthorized)
    expect(JSON.parse(response.body)['error']).to include('invalid credentials')
  end
end