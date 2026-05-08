require "test_helper"

class UserControllerTest < ActionDispatch::IntegrationTest
  setup do
    @original_clerk_url = ENV["CLERK_SIGN_IN_URL"]
    @original_clerk_sign_up_url = ENV["CLERK_SIGN_UP_URL"]
    ENV["CLERK_SIGN_IN_URL"] = "https://clerk.example.com/sign_in"
    ENV["CLERK_SIGN_UP_URL"] = "https://clerk.example.com/sign_up"
  end

  teardown do
    ENV["CLERK_SIGN_IN_URL"] = @original_clerk_url
    ENV["CLERK_SIGN_UP_URL"] = @original_clerk_sign_up_url
  end

  test "should redirect sign_in to clerk" do
    get user_sign_in_url
    assert_response :redirect
    assert_match /clerk/, response.redirect_url
  end

  test "should redirect sign_up to clerk" do
    get user_sign_up_url
    assert_response :redirect
    assert_match /clerk/, response.redirect_url
  end

  test "should redirect sign_out to root" do
    delete user_sign_out_url
    assert_redirected_to root_path
  end
end
