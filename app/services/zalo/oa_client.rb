# Wrapper around the Zalo Official Account OpenAPI
# ref: https://developers.zalo.me/docs/oa
class Zalo::OaClient
  attr_reader :access_token, :channel

  def initialize(access_token:, channel: nil)
    @access_token = access_token
    @channel = channel
  end

  OA_API_ENDPOINT = 'https://openapi.zalo.me'.freeze
  OAUTH_ENDPOINT = 'https://oauth.zalo.me'.freeze

  # https://developers.zalo.me/docs/oa/gui-tin-nhan/tin-nhan-text
  def send_text_message(user_id, text)
    body = {
      recipient: { user_id: user_id },
      message: { text: text }
    }
    post_json('/v3.0/oa/message/cs', body, 'Failed to send Zalo text message')
  end

  # https://developers.zalo.me/docs/oa/gui-tin-nhan/tin-nhan-hinh-anh
  def send_file_message(user_id, file_url, file_type: 'image')
    body = {
      recipient: { user_id: user_id },
      message: {
        attachment: {
          type: 'template',
          payload: {
            template_type: 'media',
            elements: [
              {
                media_type: 'image',
                url: file_url
              }
            ]
          }
        }
      }
    }
    post_json('/v3.0/oa/message/cs', body, 'Failed to send Zalo file message')
  end

  # https://developers.zalo.me/docs/official-account/bat-dau/kham-pha
  def get_profile(user_id)
    endpoint = "#{OA_API_ENDPOINT}/v3.0/oa/user/detail"
    params = { data: { user_id: user_id }.to_json }
    response = HTTParty.get(endpoint, query: params, headers: default_headers)
    if token_expired?(response) && refresh_access_token!
      response = HTTParty.get(endpoint, query: params, headers: default_headers)
    end
    process_json_response(response, 'Failed to fetch Zalo user profile')
    response.parsed_response['data'] || {}
  end

  def refresh_access_token!
    app_id = GlobalConfigService.load('ZALO_APP_ID', '')
    secret = GlobalConfigService.load('ZALO_APP_SECRET', '')
    refresh_token = channel.try(:refresh_token).presence || GlobalConfigService.load('ZALO_REFRESH_TOKEN', '')
    return false if app_id.blank? || secret.blank? || refresh_token.blank?

    res = HTTParty.post(
      "#{OAUTH_ENDPOINT}/v4/oa/access_token",
      headers: { 'secret_key' => secret, 'Content-Type' => 'application/x-www-form-urlencoded' },
      body: { refresh_token: refresh_token, app_id: app_id, grant_type: 'refresh_token' }
    )
    data = res.parsed_response
    if data.is_a?(Hash) && data['access_token'].present?
      @access_token = data['access_token']
      expires_in = data['expires_in'].to_i
      expires_at = expires_in.positive? ? (Time.current + expires_in.seconds) : 25.hours.from_now

      if channel.present?
        channel_updates = { access_token: data['access_token'], expires_at: expires_at }
        channel_updates[:refresh_token] = data['refresh_token'] if data['refresh_token'].present?
        channel.update!(channel_updates)
      end

      if channel.blank? || channel.id == 1
        c1 = InstallationConfig.find_or_initialize_by(name: 'ZALO_ACCESS_TOKEN')
        c1.value = data['access_token']
        c1.locked = false
        c1.save
        if data['refresh_token'].present?
          c2 = InstallationConfig.find_or_initialize_by(name: 'ZALO_REFRESH_TOKEN')
          c2.value = data['refresh_token']
          c2.locked = false
          c2.save
        end
        GlobalConfig.clear_cache
      end

      true
    else
      Rails.logger.error "Failed to refresh Zalo access token: #{res.body}"
      false
    end
  rescue StandardError => e
    Rails.logger.error "Exception refreshing Zalo access token: #{e.message}"
    false
  end

  private

  def token_expired?(response)
    parsed = response.parsed_response
    parsed.is_a?(Hash) && parsed['error'].to_i == -216
  end

  def post_json(path, body, error_prefix)
    endpoint = "#{OA_API_ENDPOINT}#{path}"
    response = HTTParty.post(endpoint, body: body.to_json, headers: default_headers)
    if token_expired?(response) && refresh_access_token!
      response = HTTParty.post(endpoint, body: body.to_json, headers: default_headers)
    end
    process_json_response(response, error_prefix)
    response.parsed_response
  end

  def default_headers
    { 'access_token' => access_token, 'Content-Type' => 'application/json', 'Accept' => 'application/json' }
  end

  def process_json_response(response, error_prefix)
    parsed = response.parsed_response
    return if response.code == 200 && parsed.is_a?(Hash) && parsed['error'].to_i.zero?

    message = parsed.is_a?(Hash) ? (parsed['message'] || parsed['error_name'] || response.body) : response.body
    Rails.logger.error "#{error_prefix}. Status: #{response.code}, Body: #{response.body}"
    raise "#{response.code}: #{message}"
  end
end
