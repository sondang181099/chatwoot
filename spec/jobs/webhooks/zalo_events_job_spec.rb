require 'rails_helper'

RSpec.describe Webhooks::ZaloEventsJob do
  subject(:job) { described_class.perform_later(params: params) }

  let!(:zalo_channel) { create(:channel_zalo) }
  let!(:params) { { :oa_id => zalo_channel.oa_id, 'event_name' => 'user_send_text' } }

  it 'enqueues the job' do
    expect { job }.to have_enqueued_job(described_class)
      .with(params: params)
      .on_queue('default')
  end

  context 'when invalid params' do
    it 'returns nil when no oa_id' do
      expect(described_class.perform_now(params: {})).to be_nil
    end

    it 'returns nil when invalid oa_id' do
      expect(described_class.perform_now(params: { 'oa_id' => 'invalid_id' })).to be_nil
    end
  end

  context 'when valid params' do
    it 'calls Zalo::IncomingMessageService' do
      process_service = double
      allow(Zalo::IncomingMessageService).to receive(:new).and_return(process_service)
      allow(process_service).to receive(:perform)
      expect(Zalo::IncomingMessageService).to receive(:new).with(inbox: zalo_channel.inbox,
                                                                 params: params.with_indifferent_access)
      expect(process_service).to receive(:perform)
      described_class.perform_now(params: params)
    end
  end
end
