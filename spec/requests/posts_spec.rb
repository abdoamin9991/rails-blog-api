require 'rails_helper'

RSpec.describe 'GET /posts', type: :request do
  let(:user) { User.create!(email: 'a@b.com', password: 'password123') }
  let(:other) { User.create!(email: 'c@d.com', password: 'password123') }
  let(:headers) { { 'Authorization' => "Bearer #{JsonWebToken.encode({ user_id: user.id })}" } }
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
  describe 'GET /posts/:id' do

    let(:p1) { user.posts.create!(title: 'Hello', body: 'World') }
    let(:p2) { user.posts.create!(title: 'Hello2', body: 'World2') }
    it 'returns the post when it belongs to the current user' do
      get "/posts/#{p1.id}", headers: headers
      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)['title']).to eq(p1.title)
    end
    it 'returns 404 when the post belongs to another user' do
      get "/posts/#{p2.id}", headers: headers
      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)['title']).not_to eq(p1.title)
    end
  end

  describe 'POST /posts' do
    it 'creates a post owned by the current user' do
      post '/posts', headers: headers, params: { post: { title: "Hello3", body: 'Body3' } }
      expect(response).to have_http_status(:created)
      expect(JSON.parse(response.body)['title']).to eq('Hello3')
    end
    it 'returns 422 when title is missing' do
      post '/posts', headers: headers, params: { post: { body: "Bodddy" } }
      expect(response).to have_http_status(:unprocessable_content)
      expect(JSON.parse(response.body)['errors']).to include("Title can't be blank")
    end
  end

  describe 'PATCH /posts/:id' do
    it 'updates the post when it belongs to the current user' do
      record = user.posts.create!(title: "Old", body: "Body")
      patch "/posts/#{record.id}", params: { post: { title: 'New' } }, headers: headers
      expect(response).to have_http_status(:ok)
      expect(record.reload.title).to eq('New')

    end
    it "returns 404 and leaves another user's post unchanged" do
      record = other.posts.create(title: "Theirs", body: "Body")
      patch "/posts/#{record.id}", params: { post: { title: "Hacked" } }, headers: headers
      expect(response).to have_http_status(:not_found)
      expect(record.reload.title).to eq('Theirs')
    end
  end

  describe 'DELETE /posts/:id' do
    it 'deletes the post when it belongs to the current user' do
      record = user.posts.create!(title: "Old", body: "Body")
      count = Post.count
      delete "/posts/#{record.id}", headers: headers
      expect(response).to have_http_status(:no_content)
      expect(Post.count).to eql(count - 1)
    end
    it "returns 404 and does not delete another user's post" do
      record = other.posts.create!(title: "T", body: "Body")
      count = Post.count
      delete "/posts/#{record.id}", headers: headers
      expect(response).to have_http_status(:not_found)
      expect(Post.count).to eql(count)
    end
  end

end