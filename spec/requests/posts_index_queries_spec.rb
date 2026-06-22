require 'rails_helper'

RSpec.describe 'GET /posts query count', type: :request do
  let(:user)    { User.create!(email: 'a@b.com', password: 'password123') }
  let(:headers) { { 'Authorization' => "Bearer #{JsonWebToken.encode({ user_id: user.id })}" } }

  def index_query_count(n)
    n.times do |i|
      post = user.posts.create!(title: "P#{i}", body: 'b')
      post.tags << Tag.create!(name: "tag-#{n}-#{i}")
    end

    count = 0
    sub = ActiveSupport::Notifications.subscribe('sql.active_record') do |*, payload|
      count += 1 unless payload[:name] == 'SCHEMA' || payload[:sql] =~ /^(BEGIN|COMMIT|SAVEPOINT|RELEASE)/
    end
    get '/posts', headers: headers
    ActiveSupport::Notifications.unsubscribe(sub)
    count
  end

  it 'runs the same number of queries regardless of post count (no N+1)' do
    expect(index_query_count(3)).to eq(index_query_count(9))
  end
end