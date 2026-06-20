require 'rails_helper'

RSpec.describe 'Comments', type: :request do
  let(:user) { User.create!(email: 'a@b.com', password: 'password123') }
  let(:other) { User.create!(email: 'c@d.com', password: 'password123') }
  let(:post_record) { user.posts.create!(title: "Hello World", body: "body") }
  let(:headers) { { 'Authorization' => "Bearer #{JsonWebToken.encode({ user_id: user.id })}" } }
  describe 'GET /posts/:post_id/comments' do
    it 'returns 401 without a token' do
      get "/posts/#{post_record.id}/comments"
      expect(response).to have_http_status(:unauthorized)
    end
    it 'returns the comments for the post' do
      get "/posts/#{post_record.id}/comments", headers: headers
      expect(response).to have_http_status(:ok)
    end
    it 'returns 404 when the post does not exist' do
      get "/posts/51/comments", headers: headers
      expect(response).to have_http_status(:not_found)
    end
  end

  describe 'POST /posts/:post_id/comments' do
    it 'creates a comment owned by the current user on the given post' do
      post "/posts/#{post_record.id}/comments", params: {
        comment: { body: 'Hi', user_id: user.id }
      }, headers: headers
      expect(response).to have_http_status(:created)
      expect(Comment.last.user).to eq(user)
    end
    it 'ignores a client-supplied user_id' do
      post "/posts/#{post_record.id}/comments", params: {
        comment: { body: 'Hi', user_id: other.id }
      }, headers: headers
      expect(response).to have_http_status(:created)
      expect(Comment.last.user).to eq(user)
    end
    it 'returns 422 when body is missing' do
      post "/posts/#{post_record.id}/comments", params: {
        comment: { user_id: user.id }
      }, headers: headers
      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body)["errors"]).to include("Body can't be blank")
    end
    it 'returns 404 when the post does not exist' do
      post "/posts/999999/comments", params: { comment: { body: 'Hi' } }, headers: headers
      expect(response).to have_http_status(:not_found)
    end
  end
end