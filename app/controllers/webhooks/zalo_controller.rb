class Webhooks::ZaloController < ActionController::API
  def process_payload
    Webhooks::ZaloEventsJob.perform_later(params: params.to_unsafe_hash)
    head :ok
  end

  def oauth_callback
    code = params[:code].to_s.strip
    oa_id = params[:oa_id].to_s.strip
    return render plain: 'Missing code or oa_id parameter from Zalo OAuth callback.', status: :bad_request if code.blank? || oa_id.blank?

    app_id = GlobalConfigService.load('ZALO_APP_ID', '')
    secret = GlobalConfigService.load('ZALO_APP_SECRET', '')
    return render plain: 'ZALO_APP_ID or ZALO_APP_SECRET is not configured.', status: :internal_server_error if app_id.blank? || secret.blank?

    channel = Channel::Zalo.find_by(oa_id: oa_id)
    if channel.blank?
      return render plain: "Zalo channel with oa_id=#{oa_id} not found. Please create the Zalo inbox in Chatwoot first, then re-authorize.",
                    status: :not_found
    end

    token_data = exchange_oauth_code(app_id, secret, code)
    unless token_data['access_token'].present?
      Rails.logger.error "Zalo OAuth token exchange failed for oa_id=#{oa_id}: #{token_data}"
      message = token_data['error_description'] || token_data['error_name'] || token_data['message'] || 'Unknown error'
      return render plain: "Failed to exchange Zalo OAuth code: #{message}", status: :unprocessable_entity
    end

    expires_in = token_data['expires_in'].to_i
    channel_updates = {
      access_token: token_data['access_token'],
      expires_at: expires_in.positive? ? (Time.current + expires_in.seconds) : 25.hours.from_now
    }
    channel_updates[:refresh_token] = token_data['refresh_token'] if token_data['refresh_token'].present?
    channel.update!(channel_updates)

    render plain: "Zalo OA #{oa_id} authorized successfully. Tokens have been updated in Chatwoot.", status: :ok
  end

  private

  def exchange_oauth_code(app_id, secret, code)
    response = HTTParty.post(
      'https://oauth.zaloapp.com/v4/oa/access_token',
      headers: {
        'secret_key' => secret,
        'Content-Type' => 'application/x-www-form-urlencoded'
      },
      body: {
        app_id: app_id,
        code: code,
        grant_type: 'authorization_code'
      }
    )
    response.parsed_response.is_a?(Hash) ? response.parsed_response : {}
  end
end
