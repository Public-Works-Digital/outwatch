class Municipality < ApplicationRecord
  # Associations
  has_many :users, dependent: :restrict_with_exception
  has_many :invitations, dependent: :destroy

  # Validations
  validates :name, presence: true, uniqueness: true
  validates :slug, presence: true, uniqueness: true, format: { with: /\A[a-z0-9-]+\z/, message: "must contain only lowercase letters, numbers, and hyphens" }

  # Callbacks
  before_validation :generate_slug, if: -> { slug.blank? && name.present? }

  # Scopes
  scope :active, -> { where(active: true) }
  scope :inactive, -> { where(active: false) }

  # Instance methods
  def admins
    users.municipality_admin
  end

  def verified_users
    users.verified
  end

  def unverified_users
    users.unverified
  end

  def activate!
    update!(active: true)
  end

  def deactivate!
    update!(active: false)
  end

  def to_param
    slug
  end

  private

  def generate_slug
    self.slug = name.parameterize if name.present?
  end
end
