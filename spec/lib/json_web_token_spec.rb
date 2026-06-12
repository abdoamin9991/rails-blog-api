require 'rails_helper'

RSpec.describe JsonWebToken do
  it 'encodes and decodes a payload round-trip' do
    token = JsonWebToken.encode({ user_id: 42 })
    expect(token).to be_a(String)

    payload = JsonWebToken.decode(token)
    expect(payload[:user_id]).to eq(42)
  end

  it 'returns nil for a garbage token' do
    payload = JsonWebToken.decode('abc')
    expect(payload).to be_nil
  end

  it 'returns nil for an expired token' do
    token = JsonWebToken.encode({ user_id: 42 }, exp: 1.hour.ago)
    expect(token).to be_a(String)
    payload = JsonWebToken.decode(token)
    expect(payload).to be_nil
  end

  it 'returns nil for a nil token' do
    payload = JsonWebToken.decode(nil)
    expect(payload).to be_nil
  end

end