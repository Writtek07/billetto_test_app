require_relative "../../app/integrations/clerk"

Rails.configuration.to_prepare do
  Rails.configuration.clerk_auth = ClerkAuth::Adapter.new(
    secret_key: ENV["CLERK_SECRET_KEY"],
    publishable_key: ENV["CLERK_PUBLISHABLE_KEY"]
  )
end
