# == Schema Information
#
# Table name: channel_zalo
#
#  id         :bigint           not null, primary key
#  account_id :integer          not null
#  oa_id      :string           not null
#  oa_name    :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
# Indexes
#
#  index_channel_zalo_on_oa_id  (oa_id) UNIQUE
#

class Channel::Zalo < ApplicationRecord
  include Channelable

  self.table_name = 'channel_zalo'
  EDITABLE_ATTRS = [:oa_id, :oa_name, :access_token, :refresh_token, :expires_at, :refresh_token_expires_at].freeze

  validates :oa_id, uniqueness: true, presence: true

  def name
    'Zalo'
  end
end
