class ApplicationController < ActionController::Base
  include Clerk::Authenticatable
  include Pagy::Method
  include CommandBusInjector

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern unless Rails.env.test?
  helper_method :current_user

  def current_user
    c = clerk
    @current_user ||= c&.user
  end
end
