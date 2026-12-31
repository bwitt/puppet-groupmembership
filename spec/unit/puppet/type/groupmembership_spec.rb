require 'spec_helper'

type_class = Puppet::Type.type(:groupmembership)

describe type_class do
  context 'parameters' do
    rec = type_class.new(name: 'wheel', members: ['root']).parameters
    subject { rec }

    it { is_expected.to have_key(:exclusive) }
    it { is_expected.to have_key(:members) }
  end

  describe 'members insync?' do
    let(:resource) { type_class.new(name: 'wheel', members: %w[root zach], exclusive: exclusive) }
    let(:property) { resource.property(:members) }

    context 'with exclusive' do
      let(:exclusive) { true }

      it { expect(property).to be_insync(%w[zach root]) }
      it { expect(property).not_to be_insync(%w[root zach foo]) }
    end

    context 'without exclusive' do
      let(:exclusive) { false }

      it { expect(property).to be_insync(%w[foo zach root]) }
      it { expect(property).not_to be_insync(%w[root]) }
    end
  end
end
