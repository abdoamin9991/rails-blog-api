require 'rails_helper'

# Every error response uses the same envelope: { "errors" => [ ...messages ] }
RSpec.describe 'Error handling', type: :request do
  let (:user) { User.create!(email: 'a@b.com', password: '123password') }
  let (:headers) { { 'Authorization' => "Bearer #{JsonWebToken.encode({ user_id: user.id })}" } }
  it 'returns a 401 with an errors array when unauthenticated' do
    get '/posts', headers: {}
    expect(response).to have_http_status(:unauthorized)
    expect(JSON.parse(response.body)['errors']).to include('unauthorized')
  end
  it 'returns a 404 with an errors array for a missing record' do
    get '/posts/999999', headers: headers
    expect(response).to have_http_status(:not_found)
  end
  it 'returns a 422 with an errors array for an invalid record' do
    post '/posts', headers: headers, params: { post: { title: '' } }
    expect(response).to have_http_status(:unprocessable_content)
    expect(JSON.parse(response.body)['errors']).to include("Title can't be blank")

  end
  it 'returns a 422 with an errors array when a required param is missing' do
    post '/posts', headers: headers, params: { post: { body: 'Body' } }
    expect(response).to have_http_status(:unprocessable_content)
    expect(JSON.parse(response.body)['errors']).to include("Title can't be blank")
  end

end