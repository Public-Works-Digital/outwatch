class Invitation < ApplicationRecord
  belongs_to :municipality
  belongs_to :inviter, class_name: 'User'

  # Role definitions - matching User model
  enum :role, {
    user: 0,
    municipality_admin: 1,
    site_admin: 2
  }

  # Validations
  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :token, presence: true, uniqueness: true
  validates :role, presence: true
  validates :expires_at, presence: true
  validate :inviter_can_invite
  validate :role_is_invitable

  # Callbacks
  before_validation :generate_token, on: :create
  before_validation :set_expiration, on: :create

  # Scopes
  scope :pending, -> { where(accepted_at: nil).where('expires_at > ?', Time.current) }
  scope :accepted, -> { where.not(accepted_at: nil) }
  scope :expired, -> { where(accepted_at: nil).where('expires_at <= ?', Time.current) }

  # Instance methods
  def pending?
    accepted_at.nil? && !expired?
  end

  def accepted?
    accepted_at.present?
  end

  def expired?
    expires_at <= Time.current
  end

  def accept!(user)
    return false if accepted? || expired?

    transaction do
      user.update!(
        municipality: municipality,
        role: role,
        verified: true  # Invited users are automatically verified
      )
      update!(accepted_at: Time.current)
    end
    true
  end

  def resend!
    return false if accepted?

    update!(
      token: SecureRandom.urlsafe_base64,
      expires_at: 7.days.from_now
    )
    # TODO: Send invitation email
    true
  end

  private

  def generate_token
    self.token = SecureRandom.urlsafe_base64 if token.blank?
  end

  def set_expiration
    self.expires_at = 7.days.from_now if expires_at.blank?
  end

  def inviter_can_invite
    return if inviter.blank?

    if role == 'municipality_admin'
      unless inviter.site_admin? || (inviter.municipality_admin? && inviter.municipality_id == municipality_id)
        errors.add(:role, 'you cannot invite admins to this municipality')
      end
    end
  end

  def role_is_invitable
    # Site admins should never be created through invitations
    # They should only be created through seeds or console
    if role == 'site_admin'
      errors.add(:role, 'cannot invite site admins through the invitation system')
    end
  end
end
