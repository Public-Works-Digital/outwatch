require 'rails_helper'

RSpec.describe Invitation, type: :model do
  describe 'associations' do
    it { should belong_to(:municipality) }
    it { should belong_to(:inviter).class_name('User') }
  end

  describe 'validations' do
    subject { build(:invitation) }

    it { should validate_presence_of(:email) }
    it { should validate_uniqueness_of(:token) }
    it { should validate_presence_of(:role) }

    it 'validates email format' do
      invitation = build(:invitation)
      invitation.email = 'invalid-email'
      expect(invitation).not_to be_valid
      expect(invitation.errors[:email]).to include('is invalid')

      invitation.email = 'valid@example.com'
      expect(invitation).to be_valid
    end
  end

  describe 'callbacks' do
    describe 'before_validation' do
      it 'generates a token if blank' do
        invitation = build(:invitation, token: nil)
        invitation.valid?
        expect(invitation.token).to be_present
      end

      it 'sets expiration if blank' do
        invitation = build(:invitation, expires_at: nil)
        invitation.valid?
        expect(invitation.expires_at).to be_present
        expect(invitation.expires_at).to be > Time.current
      end
    end
  end

  describe 'scopes' do
    let!(:pending_invitation) { create(:invitation, accepted_at: nil, expires_at: 1.day.from_now) }
    let!(:accepted_invitation) { create(:invitation, accepted_at: 1.hour.ago) }
    let!(:expired_invitation) { create(:invitation, accepted_at: nil, expires_at: 1.day.ago) }

    describe '.pending' do
      it 'returns unaccepted, unexpired invitations' do
        expect(Invitation.pending).to include(pending_invitation)
        expect(Invitation.pending).not_to include(accepted_invitation, expired_invitation)
      end
    end

    describe '.accepted' do
      it 'returns accepted invitations' do
        expect(Invitation.accepted).to include(accepted_invitation)
        expect(Invitation.accepted).not_to include(pending_invitation, expired_invitation)
      end
    end

    describe '.expired' do
      it 'returns expired, unaccepted invitations' do
        expect(Invitation.expired).to include(expired_invitation)
        expect(Invitation.expired).not_to include(pending_invitation, accepted_invitation)
      end
    end
  end

  describe 'instance methods' do
    let(:invitation) { create(:invitation) }

    describe '#pending?' do
      it 'returns true for unaccepted, unexpired invitations' do
        invitation = create(:invitation, accepted_at: nil, expires_at: 1.day.from_now)
        expect(invitation.pending?).to be true
      end

      it 'returns false for accepted invitations' do
        invitation = create(:invitation, accepted_at: 1.hour.ago)
        expect(invitation.pending?).to be false
      end

      it 'returns false for expired invitations' do
        invitation = create(:invitation, expires_at: 1.day.ago)
        expect(invitation.pending?).to be false
      end
    end

    describe '#accepted?' do
      it 'returns true when accepted_at is present' do
        invitation = create(:invitation, accepted_at: Time.current)
        expect(invitation.accepted?).to be true
      end

      it 'returns false when accepted_at is nil' do
        invitation = create(:invitation, accepted_at: nil)
        expect(invitation.accepted?).to be false
      end
    end

    describe '#expired?' do
      it 'returns true when past expiration' do
        invitation = create(:invitation, expires_at: 1.hour.ago)
        expect(invitation.expired?).to be true
      end

      it 'returns false when not past expiration' do
        invitation = create(:invitation, expires_at: 1.hour.from_now)
        expect(invitation.expired?).to be false
      end
    end

    describe '#accept!' do
      let(:user) { create(:user, email: invitation.email) }

      it 'accepts the invitation and updates user' do
        expect(invitation.accept!(user)).to be true
        expect(invitation.reload.accepted_at).to be_present
        expect(user.reload.municipality).to eq(invitation.municipality)
        expect(user.role).to eq(invitation.role)
        expect(user.verified).to be true
      end

      it 'returns false if already accepted' do
        invitation.update!(accepted_at: Time.current)
        expect(invitation.accept!(user)).to be false
      end

      it 'returns false if expired' do
        invitation.update!(expires_at: 1.day.ago)
        expect(invitation.accept!(user)).to be false
      end
    end

    describe '#resend!' do
      it 'generates new token and extends expiration' do
        old_token = invitation.token
        old_expires = invitation.expires_at

        expect(invitation.resend!).to be true
        expect(invitation.reload.token).not_to eq(old_token)
        expect(invitation.expires_at).to be > old_expires
      end

      it 'returns false if already accepted' do
        invitation.update!(accepted_at: Time.current)
        expect(invitation.resend!).to be false
      end
    end
  end
end
