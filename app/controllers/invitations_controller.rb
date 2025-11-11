class InvitationsController < ApplicationController
  before_action :set_invitation_by_token, only: [ :show, :accept ]
  before_action :authenticate_user!, only: [ :accept ]

  def show
    if @invitation.expired?
      redirect_to root_path, alert: "This invitation has expired."
    elsif @invitation.accepted?
      redirect_to root_path, alert: "This invitation has already been accepted."
    else
      # Store invitation token in session for automatic acceptance after signup
      session[:pending_invitation_token] = @invitation.token
      # Show invitation details
      @municipality = @invitation.municipality
    end
  end

  def accept
    if current_user.email != @invitation.email
      redirect_to root_path, alert: "This invitation is for a different email address."
      return
    end

    if @invitation.accept!(current_user)
      redirect_to root_path, notice: "Welcome! You are now a verified #{@invitation.role.humanize} for #{@invitation.municipality.name}!"
    else
      redirect_to root_path, alert: "Could not accept invitation. It may be expired or already accepted."
    end
  end

  private

  def set_invitation_by_token
    @invitation = Invitation.find_by!(token: params[:token])
  rescue ActiveRecord::RecordNotFound
    redirect_to root_path, alert: "Invalid invitation token."
  end
end
