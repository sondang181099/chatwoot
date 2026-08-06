# ref: https://developers.zalo.me/docs/oa/tin-nhan/gui-nhan-tin-nhan
# Zalo OA webhook events: user_send_text, user_send_image, user_send_sticker,
# user_send_link, user_send_location, user_send_audio, user_send_video,
# user_send_file, user_send_gif, user_send_voice, ...
class Zalo::IncomingMessageService
  include ::FileTypeHelper
  pattr_initialize [:inbox!, :params!]

  TEXT_EVENTS = %w[user_send_text user_send_link user_send_location].freeze
  STICKER_EVENT = 'user_send_sticker'.freeze
  FILE_EVENTS = %w[user_send_image user_send_video user_send_audio user_send_file user_send_gif].freeze
  SUPPORTED_EVENTS = (TEXT_EVENTS + [STICKER_EVENT] + FILE_EVENTS).freeze

  def perform
    return unless supported_event?
    return if params.dig('sender', 'id').blank?

    set_contact
    set_conversation

    return unless message_created?

    attach_files
    @message.save!
  end

  private

  def supported_event?
    SUPPORTED_EVENTS.include?(params['event_name'])
  end

  def message_params
    params['message'] || {}
  end

  def sender_id
    params.dig('sender', 'id').to_s
  end

  def message_created?
    @message = @conversation.messages.build(
      content: message_content,
      account_id: @inbox.account_id,
      content_type: message_content_type,
      inbox_id: @inbox.id,
      message_type: :incoming,
      sender: @contact,
      source_id: message_params['msg_id'].to_s
    )
    @message
  end

  def message_content
    case params['event_name']
    when 'user_send_text'
      message_params['text']
    when STICKER_EVENT
      sticker_image_url
    when 'user_send_link'
      link_content
    when 'user_send_location'
      location_content
    end
  end

  def message_content_type
    return 'sticker' if params['event_name'] == STICKER_EVENT

    'text'
  end

  def sticker_image_url
    sticker_url = message_params['sticker_url'] || message_params['sticker']
    "![sticker](#{sticker_url})"
  end

  def link_content
    link = message_params['link']
    return message_params['text'] if link.blank?

    url = link.is_a?(Hash) ? link['url'] : link
    title = link.is_a?(Hash) ? link['title'] : nil
    [title, url].compact.join("\n")
  end

  def location_content
    coordinates = message_params['coordinates']
    return nil if coordinates.blank?

    "https://maps.google.com/?q=#{coordinates['latitude']},#{coordinates['longitude']}"
  end

  def attach_files
    return if file_url.blank?

    response = download_file(file_url)
    return unless response

    file_name = message_params['file_name'] || "media-#{message_params['msg_id']}.#{get_file_extension(response.content_type)}"
    @message.attachments.new(
      account_id: @message.account_id,
      file_type: file_content_type(response.content_type),
      file: {
        io: response.body,
        filename: file_name,
        content_type: response.content_type
      }
    )
  end

  def file_url
    message_params['url'] || message_params['href']
  end

  def download_file(url)
    response = HTTParty.get(url, stream_body: true)
    return nil unless response.code == 200

    response
  end

  def get_file_extension(content_type)
    content_type.to_s.split('/').last.presence || 'bin'
  end

  def file_content_type(content_type)
    file_type(content_type)
  end

  def account
    @account ||= inbox.account
  end

  def oa_client
    @oa_client ||= Zalo::OaClient.new(access_token: GlobalConfigService.load('ZALO_ACCESS_TOKEN', ''))
  end

  def zalo_contact_info
    @zalo_contact_info = oa_client.get_profile(sender_id)
  rescue StandardError => e
    Rails.logger.error "Failed to fetch Zalo user profile: #{e.message}"
    {}
  end

  def set_contact
    contact_inbox = ::ContactInboxWithContactBuilder.new(
      source_id: sender_id,
      inbox: inbox,
      contact_attributes: contact_attributes
    ).perform

    @contact_inbox = contact_inbox
    @contact = contact_inbox.contact
  end

  def conversation_params
    {
      account_id: @inbox.account_id,
      inbox_id: @inbox.id,
      contact_id: @contact.id,
      contact_inbox_id: @contact_inbox.id
    }
  end

  def set_conversation
    # if lock to single conversation is disabled, we will create a new conversation if previous conversation is resolved
    @conversation = if @inbox.lock_to_single_conversation
                      @contact_inbox.conversations.last
                    else
                      @contact_inbox.conversations.where.not(status: :resolved).last
                    end
    return if @conversation

    @conversation = ::Conversation.create!(conversation_params)
  end

  def contact_attributes
    zalo_contact = zalo_contact_info
    {
      name: zalo_contact['display_name'].presence || "Zalo #{sender_id}",
      avatar_url: zalo_contact['avatar'],
      additional_attributes: { social_zalo_user_id: sender_id }
    }
  end
end
