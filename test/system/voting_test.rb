require "application_system_test_case"

class VotingTest < ApplicationSystemTestCase
  setup do
    @event = events(:one)
    # We need to set these for Clerk initialization
    ENV["CLERK_SECRET_KEY"] = "sk_test_123"
    ENV["CLERK_PUBLISHABLE_KEY"] = "pk_test_123"
  end

  test "unauthenticated user cannot see voting buttons" do
    visit root_path
    assert_selector "h1", text: "Upcoming Events"
    assert_no_button "Like"
    assert_no_button "Dislike"
    assert_link "Sign In"
  end

  test "authenticated user can vote" do
    # Mocking clerk for system tests
    user_mock = mock("user")
    user_mock.stubs(:id).returns("user_123")

    email_mock = mock("email")
    email_mock.stubs(:email_address).returns("test@example.com")
    user_mock.stubs(:email_addresses).returns([ email_mock ])

    clerk_mock = mock("clerk")
    clerk_mock.stubs(:user_id).returns("user_123")
    clerk_mock.stubs(:user).returns(user_mock)

    # Use define_method to override clerk globally for the duration of this test
    ApplicationController.send(:define_method, :clerk) { clerk_mock }

    visit root_path

    assert_text "test@example.com"
    assert_button "Like"
    assert_button "Dislike"

    within "div#event_#{@event.id}" do
      click_on "Like"
    end

    assert_text "Voted"
    assert_text "Likes: 1"

    within "div#event_#{@event.id}" do
      assert_button "Dislike"
      assert_no_button "Like"
    end

    # Switch to Dislike
    within "div#event_#{@event.id}" do
      click_on "Dislike"
    end

    assert_text "Voted"
    assert_text "Likes: 0"
    assert_text "Dislikes: 1"

    within "div#event_#{@event.id}" do
      assert_button "Like"
      assert_no_button "Dislike"
    end

    # Reset clerk method
    ApplicationController.send(:remove_method, :clerk)
  end

  test "signing out" do
    user_mock = mock("user")
    user_mock.stubs(:id).returns("user_123")

    email_mock = mock("email")
    email_mock.stubs(:email_address).returns("test@example.com")
    user_mock.stubs(:email_addresses).returns([ email_mock ])

    clerk_mock = mock("clerk")
    clerk_mock.stubs(:user_id).returns("user_123")
    clerk_mock.stubs(:user).returns(user_mock)
    clerk_mock.stubs(:session).returns({ "sid" => "sess_123" })

    # Mocking Clerk SDK for sign out
    clerk_sdk_mock = mock("clerk_sdk")
    sessions_mock = mock("sessions")
    clerk_sdk_mock.stubs(:sessions).returns(sessions_mock)
    sessions_mock.stubs(:revoke).with(session_id: "sess_123").returns(true)
    Clerk::SDK.stubs(:new).returns(clerk_sdk_mock)

    null_clerk = mock("null_clerk")
    null_clerk.stubs(:user_id).returns(nil)
    null_clerk.stubs(:user).returns(nil)
    null_clerk.stubs(:session).returns(nil)

    current_clerk = clerk_mock
    ApplicationController.send(:define_method, :clerk) { current_clerk }

    visit root_path
    assert_text "test@example.com"

    current_clerk = null_clerk
    click_on "Sign Out"

    assert_text "Signed out successfully"
    assert_link "Sign In"

    # Reset clerk method
    ApplicationController.send(:remove_method, :clerk)
  end
end
