require 'rails_helper'

RSpec.describe User, type: :model do
  describe 'validations' do
    subject { build(:user) }

    it { should validate_presence_of(:email) }
    it { should validate_uniqueness_of(:email).case_insensitive }
    it { should validate_presence_of(:password) }
    it { should validate_length_of(:password).is_at_least(6) }
  end

  describe 'Devise modules' do
    it { should have_db_column(:email).of_type(:string) }
    it { should have_db_column(:encrypted_password).of_type(:string) }
    it { should have_db_column(:reset_password_token).of_type(:string) }
    it { should have_db_column(:reset_password_sent_at).of_type(:datetime) }
    it { should have_db_column(:remember_created_at).of_type(:datetime) }
  end

  describe 'verification' do
    it { should have_db_column(:verified).of_type(:boolean) }
    it { should have_db_index(:verified) }

    it 'defaults to unverified' do
      user = User.new
      expect(user.verified).to eq(false)
    end
  end

  describe 'scopes' do
    let!(:verified_user1) { create(:user, :verified) }
    let!(:verified_user2) { create(:user, :verified) }
    let!(:unverified_user1) { create(:user, :unverified) }
    let!(:unverified_user2) { create(:user, :unverified) }

    describe '.verified' do
      it 'returns only verified users' do
        expect(User.verified).to match_array([ verified_user1, verified_user2 ])
      end
    end

    describe '.unverified' do
      it 'returns only unverified users' do
        expect(User.unverified).to match_array([ unverified_user1, unverified_user2 ])
      end
    end
  end

  describe 'instance methods' do
    let(:user) { create(:user) }

    describe '#verify!' do
      it 'sets verified to true' do
        expect(user.verified).to eq(false)
        user.verify!
        expect(user.reload.verified).to eq(true)
      end

      it 'persists the change' do
        user.verify!
        expect(User.find(user.id).verified).to eq(true)
      end
    end

    describe '#unverify!' do
      let(:verified_user) { create(:user, :verified) }

      it 'sets verified to false' do
        expect(verified_user.verified).to eq(true)
        verified_user.unverify!
        expect(verified_user.reload.verified).to eq(false)
      end

      it 'persists the change' do
        verified_user.unverify!
        expect(User.find(verified_user.id).verified).to eq(false)
      end
    end

    describe '#verified?' do
      it 'returns true when user is verified' do
        verified_user = create(:user, :verified)
        expect(verified_user.verified?).to eq(true)
      end

      it 'returns false when user is unverified' do
        expect(user.verified?).to eq(false)
      end
    end
  end

  describe 'factory' do
    it 'has a valid factory' do
      expect(build(:user)).to be_valid
    end

    it 'has a verified trait' do
      user = build(:user, :verified)
      expect(user.verified).to eq(true)
    end

    it 'has an unverified trait' do
      user = build(:user, :unverified)
      expect(user.verified).to eq(false)
    end
  end
end
