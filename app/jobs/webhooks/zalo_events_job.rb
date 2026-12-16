class Webhooks::ZaloEventsJob < ApplicationJob
  queue_as :default

  def perform(params: {})
    @params = params.with_indifferent_access
    return unless valid_event_payload?

    Zalo::IncomingMessageService.new(inbox: @channel.inbox, params: @params).perform
  end

  private

  def valid_event_payload?
    # Priority: recipient['id'] is the actual OA receiving the event in multi-OA apps
    oa_id = @params.dig(:recipient, :id).presence ||
            @params.dig('recipient', 'id').presence ||
            @params[:oa_id].presence
    @channel = Channel::Zalo.find_by(oa_id: oa_id) if oa_id.present?
    @channel.present?
  end
end
