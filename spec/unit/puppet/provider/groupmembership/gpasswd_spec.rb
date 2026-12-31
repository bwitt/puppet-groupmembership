# frozen_string_literal: true

require 'spec_helper'

describe Puppet::Type.type(:groupmembership).provider(:gpasswd) do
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
    allow(provider).to receive(:getent_group).and_return('wheel:*:0:root,foo')
    allow(provider).to receive(:execute)
  end

  describe '#members=' do
    it 'only adds the missing members when exclusive is not set' do
      provider.members = %w[root zach]
      expect(provider).to have_received(:execute).with(['/usr/bin/gpasswd', '-a', 'zach', 'wheel'], failonfail: false)
      expect(provider).not_to have_received(:execute).with(array_including('-M'), anything)
    end

    it 'sets the whole member list when exclusive is set' do
      resource[:exclusive] = true
      provider.members = %w[root zach]
      expect(provider).to have_received(:execute).with(['/usr/bin/gpasswd', '-M', 'root,zach', 'wheel'], failonfail: false)
    end
  end
end
