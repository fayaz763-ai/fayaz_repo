class ApplicationController < ActionController::Base
  helper_method :current_user, :user_signed_in?, :admin?

  private

  def current_user
    @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
  end

  def user_signed_in?
    current_user.present?
  end

  def admin?
    current_user&.admin?
  end

  def authenticate_user!
    return if user_signed_in?
    redirect_to login_path, alert: 'Please login first.'
  end

  def require_admin!
    return if admin?
    redirect_to root_path, alert: 'Not authorized.'
  end
end
