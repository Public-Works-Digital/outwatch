require 'rails_helper'

RSpec.describe Municipality, type: :model do
  describe 'validations' do
    subject { build(:municipality) }

    it { should validate_presence_of(:name) }
    it { should validate_uniqueness_of(:name) }
    it { should validate_uniqueness_of(:slug) }

    it 'requires a slug after validation' do
      municipality = Municipality.new(name: 'Test City')
      expect(municipality).to be_valid
      expect(municipality.slug).to be_present
    end

    it 'validates slug format' do
      municipality = build(:municipality, slug: 'Invalid Slug!')
      expect(municipality).not_to be_valid
      expect(municipality.errors[:slug]).to include('must contain only lowercase letters, numbers, and hyphens')

      municipality.slug = 'valid-slug-123'
      expect(municipality).to be_valid
    end
  end

  describe 'associations' do
    it { should have_many(:users).dependent(:restrict_with_exception) }
    it { should have_many(:invitations).dependent(:destroy) }
  end

  describe 'callbacks' do
    describe 'slug generation' do
      it 'generates slug from name if slug is blank' do
        municipality = Municipality.new(name: 'Test City Name')
        municipality.valid?
        expect(municipality.slug).to eq('test-city-name')
      end

      it 'does not override existing slug' do
        municipality = Municipality.new(name: 'Test City', slug: 'custom-slug')
        municipality.valid?
        expect(municipality.slug).to eq('custom-slug')
      end
    end
  end

  describe 'scopes' do
    let!(:active_municipality) { create(:municipality, active: true) }
    let!(:inactive_municipality) { create(:municipality, active: false) }

    describe '.active' do
      it 'returns only active municipalities' do
        expect(Municipality.active).to include(active_municipality)
        expect(Municipality.active).not_to include(inactive_municipality)
      end
    end

    describe '.inactive' do
      it 'returns only inactive municipalities' do
        expect(Municipality.inactive).to include(inactive_municipality)
        expect(Municipality.inactive).not_to include(active_municipality)
      end
    end
  end

  describe 'instance methods' do
    let(:municipality) { create(:municipality) }
    let(:admin_user) { create(:user, :municipality_admin, municipality: municipality) }
    let(:regular_user) { create(:user, municipality: municipality) }
    let(:verified_user) { create(:user, :verified, municipality: municipality) }

    describe '#admins' do
      it 'returns only municipality admin users' do
        expect(municipality.admins).to include(admin_user)
        expect(municipality.admins).not_to include(regular_user)
      end
    end

    describe '#verified_users' do
      it 'returns only verified users' do
        expect(municipality.verified_users).to include(verified_user)
        expect(municipality.verified_users).not_to include(regular_user)
      end
    end

    describe '#unverified_users' do
      it 'returns only unverified users' do
        expect(municipality.unverified_users).to include(regular_user)
        expect(municipality.unverified_users).not_to include(verified_user)
      end
    end

    describe '#activate!' do
      it 'sets active to true' do
        municipality = create(:municipality, active: false)
        municipality.activate!
        expect(municipality.reload.active).to be true
      end
    end

    describe '#deactivate!' do
      it 'sets active to false' do
        municipality = create(:municipality, active: true)
        municipality.deactivate!
        expect(municipality.reload.active).to be false
      end
    end

    describe '#to_param' do
      it 'returns the slug' do
        municipality = create(:municipality, slug: 'test-slug')
        expect(municipality.to_param).to eq('test-slug')
      end
    end
  end
end
