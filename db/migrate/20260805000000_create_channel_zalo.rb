class CreateChannelZalo < ActiveRecord::Migration[7.1]
  def change
    create_table :channel_zalo do |t|
      t.integer :account_id, null: false
      t.string :oa_id, null: false
      t.string :oa_name
      t.timestamps
    end

    add_index :channel_zalo, :oa_id, unique: true
  end
end
