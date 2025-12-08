class ApplicationController < ActionController::Base
 layout :set_layout
  
  private
  
  def set_layout
    # Usar layout 'devise' para todas las vistas de Devise
    if devise_controller?
      'devise'
    else
      'application'
    end
  end

  rescue_from CanCan::AccessDenied do |exception|
    redirect_to root_url, alert: exception.message
  end
  def after_sign_out_path_for(resource_or_scope)
    new_user_session_path  # Esto redirige al formulario de login
  end
  
  def current_ability
    @current_ability ||= Ability.new(current_user)
  end
end

