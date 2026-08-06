require 'rails_helper'

describe Zalo::SendOnZaloService do
  describe '#perform' do
    let(:oa_client) { double }
    let(:zalo_channel) { create(:channel_zalo) }
    let(:message) do
      create(:message, message_type: :outgoing, content: 'test',
                       conversation: create(:conversation, inbox: zalo_channel.inbox))
    end

    before do
      allow(Zalo::OaClient).to receive(:new).and_return(oa_client)
      allow(oa_client).to receive(:send_text_message).and_return('error' => 0, 'data' => { 'message_id' => '123' })
    end

    context 'when message send succeeds' do
      before do
        allow(oa_client).to receive(:send_text_message).and_return('error' => 0, 'data' => { 'message_id' => '123' })
      end

      it 'updates the message status to delivered' do
        described_class.new(message: message).perform
        message.reload
        expect(message.status).to eq('delivered')
      end
    end

    context 'when message send fails' do
      before do
        allow(oa_client).to receive(:send_text_message).and_raise('400: Invalid access token')
      end

      it 'updates the message status to failed' do
        described_class.new(message: message).perform
        message.reload
        expect(message.status).to eq('failed')
      end

      it 'updates the external error' do
        described_class.new(message: message).perform
        message.reload
        expect(message.external_error).to include('Invalid access token')
      end
    end

    context 'with message attachments' do
      it 'sends the image attachment via the OA client' do
        attachment = message.attachments.new(account_id: message.account_id, file_type: :image)
        attachment.file.attach(io: Rails.root.join('spec/assets/avatar.png').open, filename: 'avatar.png', content_type: 'image/png')
        attachment.save!

        expect(oa_client).to receive(:send_file_message).with(
          message.conversation.contact_inbox.source_id,
          message.attachments.first.file_url,
          file_type: 'image'
        ).and_return('error' => 0, 'data' => {})

        described_class.new(message: message).perform
      end
    end
  end
end
