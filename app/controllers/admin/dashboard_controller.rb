class Admin::DashboardController < Admin::BaseController
  def index
    if current_user.site_admin?
      @municipalities = Municipality.all.order(:name)
      @total_users = User.count
      @total_invitations = Invitation.count
      @pending_invitations = Invitation.pending.count
    else
      @municipality = current_user.municipality
      @users = @municipality.users
      @pending_invitations = @municipality.invitations.pending.count
      @verified_users = @users.verified.count
      @unverified_users = @users.unverified.count
    end
  end
end
