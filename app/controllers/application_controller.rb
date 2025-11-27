class ApplicationController < ActionController::Base
  protect_from_forgery with: :exception
  helper_method :current_user

  include Pundit::Authorization

  rescue_from Pundit::NotAuthorizedError do
    render json: { error: "Not authorized" }, status: :forbidden
  end

  def current_user
    # Siempre usar el admin de demo
    @current_user ||= User.find_by(email: "admin_demo@example.com")
  end

end
