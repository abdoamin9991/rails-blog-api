require 'rails_helper'

RSpec.describe Post, type: :model do
  it 'is valid with a title and body' do
    post = Post.new(title: 'Hello', body: 'World')
    expect(post).to be_valid
  end

  it 'is invalid without a title' do
    post = Post.new(body: 'World')
    expect(post).to be_invalid
    expect(post.errors[:title]).to include("can't be blank")
  end

  it 'is invalid without body' do
    post = Post.new(title: 'hello')
    expect(post).to be_invalid
    expect(post.errors[:body]).to include("can't be blank")
  end
end
