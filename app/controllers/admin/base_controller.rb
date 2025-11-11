class Admin::BaseController < ApplicationController
  before_action :authenticate_user!
  before_action :require_admin!

  private

  def require_admin!
    unless current_user.site_admin? || current_user.municipality_admin?
      redirect_to root_path, alert: "You are not authorized to access this page."
    end
  end

  def require_site_admin!
    unless current_user.site_admin?
      redirect_to root_path, alert: "Only site administrators can access this page."
    end
  end

  def require_municipality_admin!
    unless current_user.municipality_admin? || current_user.site_admin?
      redirect_to root_path, alert: "You need to be a municipality administrator to access this page."
    end
  end
end
