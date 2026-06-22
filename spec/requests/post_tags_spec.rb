require 'rails_helper'

# Tagging posts over the API: POST/PATCH /posts accept a `tag_names` array,
# find-or-create each tag, and sync the post's taggings.
RSpec.describe 'Tagging posts', type: :request do
  let(:user) { User.create!(email: 'a@b.com', password: 'password123') }
  let(:headers) { { 'Authorization' => "Bearer #{JsonWebToken.encode({ user_id: user.id })}" } }

  describe 'POST /posts with tag_names' do
    it 'creates the post and its tags' do
      post "/posts/", params: { post: { title: "title1", body: "body1", tags: %w[Rails Ruby React] } }, headers: headers
      expect(response).to have_http_status(:created)
      names = JSON.parse(response.body)['tags'].map { |t| t['name'] }
      expect(names).to include('react')
    end
    it 'reuses an existing tag instead of duplicating it' do
      Tag.create!(name: 'react')
      expect { post "/posts/", params: { post: { title: "title2", body: "body2", tags: %w[React] } }, headers: headers }
        .to change { Tag.count }.by(0)
    end
    it 'normalizes names so case/whitespace variants collapse to one tag' do
      post "/posts/", params: { post: { title: "title3", body: "body3", tags: %w[REACT] } }, headers: headers
      names = JSON.parse(response.body)['tags'].map { |t| t['name'] }
      expect(names).to include('react')
    end
    it 'collapses duplicate names within a single request' do
      post "/posts/", params: { post: { title: "title4", body: "body4", tags: %w[React REACT react] } }, headers: headers
      expect(JSON.parse(response.body)['tags'].count).to eq(1)
    end
  end

  describe 'PATCH /posts/:id with tag_names' do
    it 'replaces the post tags with the new set' do
      post "/posts/", params: { post: { title: "title5", body: "body5", tags: %w[Rails Ruby React] } }, headers: headers
      patch "/posts/#{JSON.parse(response.body)['id']}", params: { post: { title: "title5", body: "body5", tags: %w[Rails React] } }, headers: headers
      names = JSON.parse(response.body)['tags'].map { |t| t['name'] }
      expect(names).to_not include('ruby')
    end
    it 'removes all tags when given an empty array' do
      post "/posts/", params: { post: { title: "title6", body: "body6", tags: %w[Rails Ruby React] } }, headers: headers
      patch "/posts/#{JSON.parse(response.body)['id']}", params: { post: { title: "title6", body: "body6", tags: [] } }, headers: headers
      expect(JSON.parse(response.body)['tags']).to be_empty
    end
  end
end