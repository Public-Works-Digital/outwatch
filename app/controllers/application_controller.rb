class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  protected

  def after_sign_in_path_for(resource)
    if resource.is_a?(User)
      if resource.site_admin? || resource.municipality_admin?
        admin_dashboard_path
      else
        root_path
      end
    else
      super
    end
  end

  def require_site_admin!
    authenticate_user!
    unless current_user&.site_admin?
      redirect_to root_path, alert: "You must be a site administrator to access this page."
    end
  end

  def require_municipality_admin!
    authenticate_user!
    unless current_user&.municipality_admin? || current_user&.site_admin?
      redirect_to root_path, alert: "You must be a municipality administrator to access this page."
    end
  end
end
