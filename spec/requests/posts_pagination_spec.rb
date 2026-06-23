require 'rails_helper'

RSpec.describe 'GET /posts pagination', type: :request do
  let(:user) { User.create!(email: 'a@b.com', password: 'password123') }
  let(:headers) { { 'Authorization' => "Bearer #{JsonWebToken.encode({ user_id: user.id })}" } }
  before { 15.times { |i| user.posts.create!(title: "P#{i}", body: 'b') } }
  it 'returns the first page with the default page size' do
    get '/posts', headers: headers
    expect(JSON.parse(response.body).size).to eq(10)
  end
  it 'returns the requested page' do
    get '/posts?page=2', headers: headers
    expect(JSON.parse(response.body).size).to eq(5)
  end
  it 'defaults to page 1 when no page param is given' do
    get '/posts', headers: headers
    first_titles = JSON.parse(response.body).map { |p| p['title'] }
    get '/posts?page=1', headers: headers
    expect(JSON.parse(response.body).map { |p| p['title'] }).to eq(first_titles)

  end
end