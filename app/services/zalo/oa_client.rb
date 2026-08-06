# Wrapper around the Zalo Official Account OpenAPI
# ref: https://developers.zalo.me/docs/oa
class Zalo::OaClient
  pattr_initialize [:access_token!]

  OA_API_ENDPOINT = 'https://openapi.zalo.me'.freeze

  # https://developers.zalo.me/docs/oa/gui-tin-nhan/tin-nhan-text
  def send_text_message(user_id, text)
    body = {
      recipient: { user_id: user_id },
      message: { text: text }
    }
    post_json('/v3.0/oa/message', body, 'Failed to send Zalo text message')
  end

  # https://developers.zalo.me/docs/oa/gui-tin-nhan/tin-nhan-hinh-anh
  def send_file_message(user_id, file_url, file_type: 'image')
    body = {
      recipient: { user_id: user_id },
      file: { file_type: file_type, url: file_url, checksum: Digest::MD5.hexdigest(file_url) }
    }
    post_json('/v3.0/oa/sendfile', body, 'Failed to send Zalo file message')
  end

  # https://developers.zalo.me/docs/oa/gui-tin-nhan/lay-thong-tin-nguoi-dung-1
  def get_profile(user_id)
    endpoint = "#{OA_API_ENDPOINT}/v2.0/oa/getprofile"
    params = { data: { user_id: user_id }.to_json }
    response = HTTParty.get(endpoint, query: params, headers: default_headers)
    process_json_response(response, 'Failed to fetch Zalo user profile')
    response.parsed_response['data'] || {}
  end

  private

  def post_json(path, body, error_prefix)
    endpoint = "#{OA_API_ENDPOINT}#{path}"
    response = HTTParty.post(endpoint, body: body.to_json, headers: default_headers)
    process_json_response(response, error_prefix)
    response.parsed_response
  end

  def default_headers
    { 'access_token': access_token, 'Content-Type': 'application/json', Accept: 'application/json' }
  end

  def process_json_response(response, error_prefix)
    parsed = response.parsed_response
    return if response.code == 200 && parsed.is_a?(Hash) && parsed['error'].to_i.zero?

    message = parsed.is_a?(Hash) ? (parsed['message'] || parsed['error_name'] || response.body) : response.body
    Rails.logger.error "#{error_prefix}. Status: #{response.code}, Body: #{response.body}"
    raise "#{response.code}: #{message}"
  end
end
