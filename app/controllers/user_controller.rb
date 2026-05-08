class UserController < ApplicationController
  def sign_in
    redirect_to root_path if clerk&.user_id
    redirect_to "#{ENV["CLERK_SIGN_IN_URL"]}?redirect_url=#{root_url}", allow_other_host: true
  end

  def sign_up
    redirect_to root_path if clerk&.user_id
    redirect_to "#{ENV["CLERK_SIGN_UP_URL"]}?redirect_url=#{root_url}", allow_other_host: true
  end

  def sign_out
    clerk_session_id = clerk.session&.dig("sid")
    if clerk_session_id
      Clerk::SDK.new.sessions.revoke(session_id: clerk_session_id)
    end

    session.clear
    cookies.delete(:__session)
    cookies.delete(:__clerk_db_jwt)

    redirect_to root_path, notice: "Signed out successfully"
  end
end
