require 'rails_helper'

RSpec.describe Channel::Zalo do
  let(:channel) { create(:channel_zalo) }

  it { is_expected.to validate_presence_of(:oa_id) }
  it { is_expected.to validate_presence_of(:account_id) }
  it { is_expected.to belong_to(:account) }
  it { is_expected.to have_one(:inbox).dependent(:destroy_async) }

  describe 'validations' do
    subject { create(:channel_zalo) }

    it { is_expected.to validate_uniqueness_of(:oa_id) }
  end

  describe '#name' do
    it 'returns Zalo' do
      expect(channel.name).to eq('Zalo')
    end
  end
end
