class Webhooks::ZaloEventsJob < ApplicationJob
  queue_as :default

  def perform(params: {})
    @params = params.with_indifferent_access
    return unless valid_event_payload?

    Zalo::IncomingMessageService.new(inbox: @channel.inbox, params: @params).perform
  end

  private

  def valid_event_payload?
    @channel = Channel::Zalo.find_by(oa_id: @params[:oa_id]) if @params[:oa_id].present?
  end
end
