# frozen_string_literal: true

class Users::SessionsController < Devise::SessionsController
  # POST /resource/sign_in
  def create
    super do |resource|
      if resource.persisted?
        # Check for pending invitations when user signs in
        check_and_accept_invitation(resource)
      end
    end
  end

  protected

  def check_and_accept_invitation(user)
    # First check session for pending invitation token
    if session[:pending_invitation_token]
      invitation = Invitation.pending.find_by(token: session[:pending_invitation_token])

      if invitation && invitation.email == user.email
        if invitation.accept!(user)
          session.delete(:pending_invitation_token)
          flash[:notice] = "Welcome back! You've been automatically verified as #{user.role.humanize} for #{user.municipality.name} through your invitation."
          return true
        end
      end
    end

    # Check for any pending invitation by email
    invitation = Invitation.pending.find_by(email: user.email)

    if invitation
      if invitation.accept!(user)
        flash[:notice] = "Welcome back! You've been automatically verified as #{user.role.humanize} for #{user.municipality.name} through your invitation."
        return true
      end
    end

    false
  end
end
