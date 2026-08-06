# frozen_string_literal: true

FactoryBot.define do
  factory :channel_zalo, class: 'Channel::Zalo' do
    oa_id { SecureRandom.uuid }
    oa_name { 'My Zalo OA' }
    inbox
    account
  end
end
