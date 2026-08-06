require 'rails_helper'

RSpec.describe 'Webhooks::ZaloController', type: :request do
  describe 'POST /webhooks/zalo/{:oa_id}' do
    it 'call the zalo events job with the params' do
      allow(Webhooks::ZaloEventsJob).to receive(:perform_later)
      expect(Webhooks::ZaloEventsJob).to receive(:perform_later)
      post '/webhooks/zalo/oa_id', params: { content: 'hello' }
      expect(response).to have_http_status(:success)
    end
  end
end
