# frozen_string_literal: true

require 'spec_helper'

describe Puppet::Type.type(:groupmembership).provider(:groupmod) do
  let(:resource) do
    Puppet::Type.type(:groupmembership).new(
      name: 'wheel',
      members: %w[root zach],
      provider: provider,
    )
  end

  let(:provider) { described_class.new(name: 'wheel') }

  before do
    resource
    allow(provider).to receive(:execute)
  end

  describe '#members=' do
    it 'adds the members when exclusive is not set' do
      provider.members = %w[root zach]
      expect(provider).to have_received(:execute).with(['/usr/sbin/groupmod', '-U', '+root,zach', 'wheel'], failonfail: false)
    end
  end
end
