require 'rails_helper'

# Transactional integrity: a rejected post write must not mutate tags
# or leave orphan Tag rows behind.
RSpec.describe 'Post/tag write integrity', type: :request do
  let(:user) { User.create!(email: 'a@b.com', password: 'password123') }
  let(:headers) { { 'Authorization' => "Bearer #{JsonWebToken.encode({ user_id: user.id })}" } }

  describe 'failed create' do
    it 'returns 422 when the post is invalid' do
      post '/posts', params: {
        post: {
          title: "",
          body: "b",
        }
      }, headers: headers
      expect(response).to have_http_status(:unprocessable_content)
    end
    it 'creates no orphan Tag rows' do
      expect {
        post '/posts', headers: headers, params: {
          post: {
            title: "",
            body: "b",
            tags: %w[ghost phantom]
          }
        }
      }.not_to change(Tag, :count)
    end
  end

  describe 'failed update' do
    it 'returns 422 when the post is invalid' do
      post '/posts', params: { post: { title: '', body: 'b' } }, headers: headers
      expect(response).to have_http_status(:unprocessable_content)
    end
    it "leaves the post's existing tags unchanged" do
      p = user.posts.create!(title: 'ok', body: 'b', tags: [Tag.create!(name: 'keep')])
      patch "/posts/#{p.id}", params: { post: { title: '', tags: %w[changed] } }, headers: headers
      expect(response).to have_http_status(:unprocessable_content)
      expect(p.reload.tags.map(&:name)).to eq(['keep'])
    end

  end
end