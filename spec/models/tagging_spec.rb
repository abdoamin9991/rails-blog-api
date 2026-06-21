require 'rails_helper'

RSpec.describe Tagging, type: :model do
  let(:user) { User.create!(email: 'a@b.com', password: 'password123') }
  let(:post_record) { user.posts.create!(title: 'P', body: 'B') }
  let(:tag) { Tag.create!(name: 'rails') }

  it 'is valid with a post and a tag' do
    post_record.tags << tag
    expect(post_record.tags).to include(tag)
  end
  it 'is invalid when the same tag is added to the same post twice' do
    Tagging.create!(post: post_record, tag: tag)
    dup = Tagging.new(post: post_record, tag: tag)
    expect(dup).to be_invalid
    expect(dup.errors[:tag_id]).to include("has already been taken")
  end
end