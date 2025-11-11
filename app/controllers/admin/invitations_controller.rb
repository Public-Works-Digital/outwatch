class Admin::InvitationsController < Admin::BaseController
  before_action :set_municipality
  before_action :set_invitation, only: [ :destroy, :resend ]
  before_action :authorize_invitation_management

  def index
    @invitations = @municipality.invitations.includes(:inviter).order(created_at: :desc)
    @pending_invitations = @invitations.pending
    @accepted_invitations = @invitations.accepted
    @expired_invitations = @invitations.expired
  end

  def new
    @invitation = @municipality.invitations.build
  end

  def create
    @invitation = @municipality.invitations.build(safe_invitation_params)
    @invitation.inviter = current_user
    @invitation.role = determine_invitation_role

    if @invitation.save
      # TODO: Send invitation email
      InvitationMailer.invite(@invitation).deliver_later
      redirect_to admin_municipality_invitations_path(@municipality),
                  notice: "Invitation sent to #{@invitation.email}"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def resend
    if @invitation.resend!
      # TODO: Send invitation email
      InvitationMailer.invite(@invitation).deliver_later
      redirect_to admin_municipality_invitations_path(@municipality),
                  notice: "Invitation resent to #{@invitation.email}"
    else
      redirect_to admin_municipality_invitations_path(@municipality),
                  alert: "Could not resend invitation"
    end
  end

  def destroy
    if @invitation.pending?
      @invitation.destroy
      redirect_to admin_municipality_invitations_path(@municipality),
                  notice: "Invitation cancelled"
    else
      redirect_to admin_municipality_invitations_path(@municipality),
                  alert: "Cannot cancel an accepted invitation"
    end
  end

  private

  def set_municipality
    if current_user.site_admin?
      @municipality = Municipality.find_by!(slug: params[:municipality_id])
    else
      @municipality = current_user.municipality
    end
  end

  def set_invitation
    @invitation = @municipality.invitations.find(params[:id])
  end

  def authorize_invitation_management
    unless current_user.can_manage_municipality?(@municipality)
      redirect_to root_path, alert: "You are not authorized to manage invitations for this municipality."
    end
  end

  # Only permit safe parameters - no role in mass assignment
  def safe_invitation_params
    params.require(:invitation).permit(:email)
  end

  # Explicitly determine and validate the role
  def determine_invitation_role
    if current_user.site_admin?
      # Site admins can choose between user and municipality_admin roles
      requested_role = params.dig(:invitation, :role)
      allowed_roles = [ "user", "municipality_admin" ]

      # Validate and return the role, defaulting to municipality_admin if invalid
      allowed_roles.include?(requested_role) ? requested_role : "municipality_admin"
    else
      # Municipality admins can only invite other municipality admins
      "municipality_admin"
    end
  end
end
