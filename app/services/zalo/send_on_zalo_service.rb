class Zalo::SendOnZaloService < Base::SendOnChannelService
  SUPPORTED_IMAGE_CONTENT_TYPES = %w[image/jpeg image/png image/gif].freeze
  MAX_IMAGE_SIZE = 25.megabytes

  private

  def channel_class
    Channel::Zalo
  end

  def perform_reply
    send_message
    Messages::StatusUpdateService.new(message, 'delivered').perform
  rescue StandardError => e
    Rails.logger.error "Failed to send Zalo message: #{e.message}"
    Messages::StatusUpdateService.new(message, 'failed', e.message).perform
  end

  def send_message
    oa_client.send_text_message(contact_inbox.source_id, message.outgoing_content) if message.content.present?

    message.attachments.each do |attachment|
      validate_attachment_support!(attachment)
      oa_client.send_file_message(contact_inbox.source_id, attachment.file_url, file_type: 'image')
    end
  end

  def validate_attachment_support!(attachment)
    raise 'Only image attachments are supported on Zalo.' unless attachment.image?
    raise 'Zalo supports only JPG, PNG and GIF images.' unless SUPPORTED_IMAGE_CONTENT_TYPES.include?(attachment.file.content_type)
    raise 'Zalo image attachments must be smaller than 25 MB.' if attachment.file.byte_size > MAX_IMAGE_SIZE
  end

  def oa_client
    token = channel.try(:access_token).presence || GlobalConfigService.load('ZALO_ACCESS_TOKEN', '')
    @oa_client ||= Zalo::OaClient.new(access_token: token, channel: channel)
  end
end
