class Zalo::RefreshTokensService
  REFRESH_BEFORE_EXPIRY = 6.hours

  def perform
    Channel::Zalo.where.not(refresh_token: [nil, '']).find_each do |channel|
      next if channel.expires_at.present? && channel.expires_at > REFRESH_BEFORE_EXPIRY.from_now

      client = Zalo::OaClient.new(access_token: channel.access_token.to_s, channel: channel)
      if client.refresh_access_token!
        Rails.logger.info "Zalo OA #{channel.oa_id} token refreshed proactively (expires_at=#{channel.reload.expires_at})"
      else
        Rails.logger.error "Zalo OA #{channel.oa_id} proactive token refresh failed"
      end
    rescue StandardError => e
      Rails.logger.error "Zalo OA #{channel.oa_id} proactive token refresh exception: #{e.message}"
    end
  end
end
