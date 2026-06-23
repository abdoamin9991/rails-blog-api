require 'rails_helper'

RSpec.describe Pagination do
  let(:user) { User.create!(email: 'a@b.com', password: 'password123') }

  before { 15.times { |i| user.posts.create!(title: "P#{i}", body: 'b') } }

  it 'limits to the default page size' do
    expect(Pagination.call(user.posts, {}).size).to eq(10)
  end
  it 'returns the requested page via offset' do
    expect(Pagination.call(user.posts, { page: 2 }).size).to eq(5)
  end
  it 'caps limit at the maximum' do
    rel = Pagination.call(user.posts, { limit: 999 })
    expect(rel.limit_value).to eq(50)
  end
  it 'floors page to 1 for missing or junk values' do
    expect(Pagination.call(user.posts, { page: 'abc' }).to_a).to eq(Pagination.call(user.posts, { page: 1 }).to_a)
  end
end