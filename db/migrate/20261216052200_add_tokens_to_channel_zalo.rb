class AddTokensToChannelZalo < ActiveRecord::Migration[7.1]
  def change
    add_column :channel_zalo, :access_token, :text unless column_exists?(:channel_zalo, :access_token)
    add_column :channel_zalo, :refresh_token, :text unless column_exists?(:channel_zalo, :refresh_token)
    add_column :channel_zalo, :expires_at, :datetime unless column_exists?(:channel_zalo, :expires_at)
    add_column :channel_zalo, :refresh_token_expires_at, :datetime unless column_exists?(:channel_zalo, :refresh_token_expires_at)
  end
end
