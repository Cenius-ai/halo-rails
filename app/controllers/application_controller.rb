class ApplicationController < ActionController::Base
  # Standard CSRF protection
  protect_from_forgery with: :exception

  # Helper for current user from session
  helper_method :current_user, :logged_in?

  private

  def current_user
    @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
  end

  def logged_in?
    current_user.present?
  end

  def authenticate_admin!
    unless logged_in?
      session[:return_to] = request.fullpath
      redirect_to admin_login_path, alert: "Please log in to access the admin area."
    end
  end

  def redirect_back_or(default)
    redirect_to(session.delete(:return_to) || default)
  end
end
