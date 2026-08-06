require 'rails_helper'

describe Zalo::IncomingMessageService do
  let(:zalo_channel) { create(:channel_zalo) }
  let(:inbox) { zalo_channel.inbox }
  let(:oa_client) { double }

  before do
    allow(Zalo::OaClient).to receive(:new).and_return(oa_client)
    allow(oa_client).to receive(:get_profile).and_return(
      'user_id' => 'user_123',
      'display_name' => 'Zalo User',
      'avatar' => 'https://example.com/avatar.png'
    )
  end

  describe '#perform' do
    context 'with user_send_text event' do
      let(:params) do
        {
          'event_name' => 'user_send_text',
          'sender' => { 'id' => 'user_123' },
          'message' => { 'msg_id' => 'msg_123', 'text' => 'Hello' }
        }
      end

      it 'creates a message' do
        service = described_class.new(inbox: inbox, params: params)
        expect { service.perform }.to change { inbox.messages.count }.by(1)
        expect(inbox.messages.last.content).to eq('Hello')
        expect(inbox.messages.last.source_id).to eq('msg_123')
      end

      it 'creates a contact with the zalo user id' do
        described_class.new(inbox: inbox, params: params).perform
        contact = inbox.contacts.last
        expect(contact.additional_attributes['social_zalo_user_id']).to eq('user_123')
      end
    end

    context 'with unsupported event' do
      let(:params) do
        {
          'event_name' => 'user_reaction',
          'sender' => { 'id' => 'user_123' },
          'message' => { 'msg_id' => 'msg_123' }
        }
      end

      it 'does not create a message' do
        service = described_class.new(inbox: inbox, params: params)
        expect { service.perform }.not_to(change { inbox.messages.count })
      end
    end

    context 'when sender id is blank' do
      let(:params) do
        {
          'event_name' => 'user_send_text',
          'sender' => { 'id' => '' },
          'message' => { 'msg_id' => 'msg_123', 'text' => 'Hello' }
        }
      end

      it 'does not create a message' do
        service = described_class.new(inbox: inbox, params: params)
        expect { service.perform }.not_to(change { inbox.messages.count })
      end
    end
  end
end
