require 'rails_helper'

RSpec.describe 'POST /signup', type: :request do
  it 'creates a user' do
    post '/signup', params: { user: { email: 'a@b.com', password: 'password123' } }
    expect(response).to have_http_status(:created)
    expect(JSON.parse(response.body)['email']).to eq('a@b.com')
  end
  it 'returns 422 when email is missing' do
    post '/signup', params: { user: { password: 'password123' } }
    expect(response).to have_http_status(:unprocessable_entity)
    expect(JSON.parse(response.body)['errors']).to include("Email can't be blank")
  end
  it "doesn't include password_digest in response" do
    post '/signup', params: { user: { email: 'a@b.com', password: 'password123' } }
    expect(JSON.parse(response.body)).to_not have_key('password_digest')
  end
end