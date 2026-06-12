require 'rails_helper'

RSpec.describe User, type: :model do
  it 'is valid with email+password' do
    user = User.new(email: 'abdo.amin9991@gmail.com', password: 'password123', password_confirmation: 'password123')
    expect(user).to be_valid
  end
  it 'is invalid without email' do
    user = User.build(password: 'password123', password_confirmation: 'password123')
    expect(user).to be_invalid
    expect(user.errors[:email]).to include("can't be blank")
  end
  it 'is invalid with duplicate email' do
    User.create!(email: 'abdo.amin9991@gmail.com', password: 'password123', password_confirmation: 'password123')
    user = User.build(email: 'abdo.amin9991@gmail.com', password: 'password123', password_confirmation: 'password123')
    expect(user).to be_invalid
    expect(user.errors[:email]).to include("has already been taken")
  end
  describe 'authenticate' do
    let(:user) { User.new(email: 'a@b.com', password: 'password123')}

    it 'returns the user for correct password' do
      expect(user.authenticate('password123')).to eq(user)
    end

    it 'returns false for incorrect password' do
      expect(user.authenticate('456')).to be(false)
    end
  end
end
