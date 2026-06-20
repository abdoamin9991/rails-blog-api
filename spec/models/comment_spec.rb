require 'rails_helper'

RSpec.describe Comment, type: :model do
  let(:user) { User.create!(email: "a@b.com", password: 'Password123') }
  let(:post) { user.posts.create(title: "P1", body: "body") }
  it 'is valid with a body, post, and user' do
    record = post.comments.create(body: "test", user: user)
    expect(record).to be_valid
  end
  it 'is invalid without a body' do
    record = post.comments.create(user: user)
    expect(record.errors[:body]).to include("can't be blank")
  end
  it 'is invalid without a post' do
    record = Comment.create(body: 'hi', user: user)
    expect(record.errors[:post]).to include("must exist")
  end
  it 'is invalid without a user' do
    record = post.comments.create(body: "test")
    expect(record.errors[:user]).to include("must exist")
  end
end