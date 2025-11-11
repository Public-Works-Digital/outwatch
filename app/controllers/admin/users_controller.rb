class Admin::UsersController < Admin::BaseController
  before_action :set_municipality
  before_action :set_user, only: [ :show, :verify, :unverify, :promote, :demote ]
  before_action :authorize_user_management

  def index
    @users = @municipality.users.order(:email)
    @verified_users = @users.verified
    @unverified_users = @users.unverified
    @admins = @users.admins
  end

  def show
  end

  def verify
    if current_user.can_verify_users? && @user.municipality_id == @municipality.id
      @user.verify!
      redirect_to admin_municipality_users_path(@municipality),
                  notice: "#{@user.email} has been verified."
    else
      redirect_to admin_municipality_users_path(@municipality),
                  alert: "You cannot verify this user."
    end
  end

  def unverify
    if current_user.can_verify_users? && @user.municipality_id == @municipality.id
      @user.unverify!
      redirect_to admin_municipality_users_path(@municipality),
                  notice: "#{@user.email} has been unverified."
    else
      redirect_to admin_municipality_users_path(@municipality),
                  alert: "You cannot unverify this user."
    end
  end

  def promote
    if current_user.site_admin? && @user != current_user
      @user.update!(role: "municipality_admin")
      redirect_to admin_municipality_users_path(@municipality),
                  notice: "#{@user.email} is now a municipality administrator."
    else
      redirect_to admin_municipality_users_path(@municipality),
                  alert: "Only site admins can promote users to administrators."
    end
  end

  def demote
    if current_user.site_admin? && @user != current_user
      @user.update!(role: "user")
      redirect_to admin_municipality_users_path(@municipality),
                  notice: "#{@user.email} is now a regular user."
    else
      redirect_to admin_municipality_users_path(@municipality),
                  alert: "Only site admins can demote administrators."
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

  def set_user
    @user = @municipality.users.find(params[:id])
  end

  def authorize_user_management
    unless current_user.can_manage_municipality?(@municipality)
      redirect_to root_path, alert: "You are not authorized to manage users for this municipality."
    end
  end
end
