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

    @message.save!
    attach_files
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
      source_id: message_params['msg_id'].to_s,
      created_at: message_timestamp
    )
    @message
  end

  def message_timestamp
    raw_ts = params['timestamp'] || params.dig('message', 'timestamp') || message_params['timestamp']
    return Time.current if raw_ts.blank?

    ts = raw_ts.to_i
    ts > 10_000_000_000 ? Time.zone.at(ts / 1000.0) : Time.zone.at(ts)
  rescue StandardError
    Time.current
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
    else
      message_params['text']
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
    raw_attachments = message_params['attachments']
    if raw_attachments.is_a?(Array) && raw_attachments.present?
      raw_attachments.each do |att|
        payload = att['payload'] || {}
        url = payload['url'].presence || payload['thumbnail'].presence
        name = payload['name'].presence
        attach_single_file(url, file_name: name) if url.present?
      end
    elsif file_url.present?
      attach_single_file(file_url, file_name: message_params['file_name'])
    end
  end

  def attach_single_file(url, file_name: nil)
    down_file = download_with_retry(url)
    raise "Downloaded file from #{url} is empty or blank" unless down_file && down_file.size.to_i.positive?

    raw_ct = down_file.content_type.to_s
    content_type = (raw_ct == 'image/jpg' || raw_ct.blank?) ? 'image/jpeg' : raw_ct
    name = file_name.presence || down_file.original_filename.presence || "media-#{message_params['msg_id']}.#{get_file_extension(content_type)}"

    determined_type = file_content_type(content_type, url: url, file_name: name)

    attachment = @message.attachments.create!(
      account_id: @message.account_id,
      file_type: determined_type
    )
    attachment.file.attach(
      io: down_file,
      filename: name,
      content_type: content_type
    )
  rescue StandardError => e
    Rails.logger.error "Failed to download/attach Zalo file from #{url}: #{e.message}"
    raise e
  end

  def download_with_retry(url, max_attempts: 3)
    attempts = 0
    while attempts < max_attempts
      attempts += 1
      file = Down.download(url)
      return file if file && file.size.to_i.positive?

      sleep 1 if attempts < max_attempts
    end
    nil
  rescue StandardError => e
    Rails.logger.warn "Down.download attempt failed for #{url}: #{e.message}"
    nil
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

  def file_content_type(content_type, url: nil, file_name: nil)
    return :image if params['event_name'] == 'user_send_image'
    return :video if params['event_name'] == 'user_send_video'
    return :audio if params['event_name'] == 'user_send_audio'

    ext = File.extname(file_name.to_s).delete_prefix('.').presence ||
          File.extname(url.to_s.split('?').first).delete_prefix('.').presence ||
          get_file_extension(content_type)
    ext_down = ext.to_s.downcase
    return :image if %w[jpg jpeg png gif webp bmp svg].include?(ext_down)
    return :video if %w[mp4 webm mov avi mkv].include?(ext_down)
    return :audio if %w[mp3 wav ogg m4a aac].include?(ext_down)

    file_type(content_type)
  end

  def account
    @account ||= inbox.account
  end

  def oa_client
    token = inbox.channel.try(:access_token).presence || GlobalConfigService.load('ZALO_ACCESS_TOKEN', '')
    @oa_client ||= Zalo::OaClient.new(access_token: token, channel: inbox.channel)
  end

  def zalo_contact_info
    @zalo_contact_info = oa_client.get_profile(sender_id)
  rescue StandardError => e
    Rails.logger.error "Failed to fetch Zalo user profile: #{e.message}"
    {}
  end

  def set_contact
    attrs = contact_attributes
    contact_inbox = ::ContactInboxWithContactBuilder.new(
      source_id: sender_id,
      inbox: inbox,
      contact_attributes: attrs
    ).perform

    @contact_inbox = contact_inbox
    @contact = contact_inbox.contact

    if @contact.present?
      if @contact.name.to_s.start_with?('Zalo ') && attrs[:name].present? && !attrs[:name].start_with?('Zalo ')
        @contact.update(name: attrs[:name])
      end
      if attrs[:avatar_url].present?
        if @contact.avatar.attached? && !ActiveStorage::Blob.service.exist?(@contact.avatar.blob.key)
          @contact.avatar.purge
        end
        ::Avatar::AvatarFromUrlJob.perform_later(@contact, attrs[:avatar_url])
      end
    end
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
    avatar_url = zalo_contact['avatar'].presence || zalo_contact.dig('avatars', '240').presence || zalo_contact.dig('avatars', '120').presence
    {
      name: zalo_contact['display_name'].presence || "Zalo #{sender_id}",
      avatar_url: avatar_url,
      additional_attributes: { social_zalo_user_id: sender_id }
    }
  end
end
