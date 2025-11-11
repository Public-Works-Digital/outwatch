# frozen_string_literal: true

class Users::RegistrationsController < Devise::RegistrationsController
  before_action :configure_sign_up_params, only: [ :create ]
  before_action :configure_account_update_params, only: [ :update ]
  before_action :load_municipalities, only: [ :new, :create ]

  # GET /resource/sign_up
  def new
    super do |resource|
      # Check if there's a pending invitation in the session
      if session[:pending_invitation_token]
        @invitation = Invitation.pending.find_by(token: session[:pending_invitation_token])
        if @invitation
          # Pre-fill email if coming from invitation
          resource.email = @invitation.email
          @has_pending_invitation = true
        end
      end
    end
  end

  # POST /resource
  def create
    super do |resource|
      if resource.persisted?
        # First check session for pending invitation token
        invitation_accepted = false

        if session[:pending_invitation_token]
          pending_invitation = Invitation.pending.find_by(token: session[:pending_invitation_token])

          if pending_invitation && pending_invitation.email == resource.email
            if pending_invitation.accept!(resource)
              invitation_accepted = true
              session.delete(:pending_invitation_token)
              flash[:notice] = "Welcome! You've been automatically verified as #{resource.role.humanize} for #{resource.municipality.name} through your invitation."
            end
          end
        end

        # If no session invitation, check for any pending invitation by email
        if !invitation_accepted
          pending_invitation = Invitation.pending.find_by(email: resource.email)

          if pending_invitation
            if pending_invitation.accept!(resource)
              flash[:notice] = "Welcome! You've been automatically verified as #{resource.role.humanize} for #{resource.municipality.name} through your invitation."
            end
          end
        end
      end
    end
  end

  # GET /resource/edit
  def edit
    super
  end

  # PUT /resource
  def update
    super
  end

  protected

  def load_municipalities
    @municipalities = Municipality.active.order(:name)
  end

  # If you have extra params to permit, append them to the sanitizer.
  def configure_sign_up_params
    devise_parameter_sanitizer.permit(:sign_up, keys: [ :municipality_id ])
  end

  # If you have extra params to permit, append them to the sanitizer.
  def configure_account_update_params
    devise_parameter_sanitizer.permit(:account_update, keys: [ :municipality_id ])
  end

  # The path used after sign up.
  def after_sign_up_path_for(resource)
    if resource.municipality_admin? || resource.site_admin?
      admin_dashboard_path
    else
      super(resource)
    end
  end

  # The path used after sign up for inactive accounts.
  def after_inactive_sign_up_path_for(resource)
    super(resource)
  end
end
