class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  # Associations
  belongs_to :municipality, optional: true
  has_many :sent_invitations, class_name: "Invitation", foreign_key: "inviter_id", dependent: :destroy

  # Role definitions
  enum :role, {
    user: 0,
    municipality_admin: 1,
    site_admin: 2
  }, default: :user

  # Validations
  validates :municipality, presence: true, unless: -> { site_admin? || pending_site_admin_invitation? }

  def pending_site_admin_invitation?
    # Check if there's a pending site admin invitation for this email
    return false if email.blank?
    Invitation.pending.where(email: email, role: "site_admin").exists?
  end

  # Scopes for verification status
  scope :verified, -> { where(verified: true) }
  scope :unverified, -> { where(verified: false) }

  # Scopes for roles within a municipality
  scope :in_municipality, ->(municipality) { where(municipality: municipality) }
  scope :admins, -> { where(role: [ :municipality_admin, :site_admin ]) }

  # Verification methods
  def verify!
    update!(verified: true)
  end

  def unverify!
    update!(verified: false)
  end

  # Authorization helpers
  def can_manage_municipality?(municipality)
    site_admin? || (municipality_admin? && self.municipality_id == municipality.id)
  end

  def can_verify_users?
    municipality_admin? || site_admin?
  end

  def can_create_municipalities?
    site_admin?
  end

  def can_invite_admins?
    site_admin? || municipality_admin?
  end
end
