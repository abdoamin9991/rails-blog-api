require 'rails_helper'

RSpec.describe Tag, type: :model do
  let(:user) { User.create!(email: 'a@b.com', password: 'password123') }

  it 'is valid with a name' do
    tag = Tag.create!(name: 'rails')
    expect(tag).to be_valid
  end
  it 'is invalid without a name' do
    tag = Tag.new
    expect(tag).to be_invalid
  end
  it 'is invalid with a duplicate name' do
    Tag.create!(name: 'rails')
    tag = Tag.new(name: 'rails')
    expect(tag).to be_invalid
  end
  it 'has many posts through taggings' do
    post = user.posts.create!(title: 'Rails', body: 'Rails is great')
    tag = Tag.create!(name: 'rails')
    post.tags << tag
    expect(post.tags).to include(tag)
  end
end