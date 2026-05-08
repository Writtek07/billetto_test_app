require "test_helper"

class EventControllerTest < ActionDispatch::IntegrationTest
  setup do
    @event = events(:one)
  end

  test "should get index" do
    get events_url
    assert_response :success
  end

  test "should redirect upvote to sign in if not authenticated" do
    post upvote_event_url(@event)
    assert_redirected_to user_sign_in_path
  end

  test "should redirect downvote to sign in if not authenticated" do
    post downvote_event_url(@event)
    assert_redirected_to user_sign_in_path
  end

  test "should upvote if authenticated" do
    # We need to mock clerk.user_id to be present
    user_mock = mock("user")
    user_mock.stubs(:id).returns("user_123")

    clerk_mock = mock("clerk")
    clerk_mock.stubs(:user_id).returns("user_123")
    clerk_mock.stubs(:user).returns(user_mock)

    ApplicationController.any_instance.stubs(:clerk).returns(clerk_mock)

    post upvote_event_url(@event)
    assert_redirected_to events_path
    assert_equal "Voted", flash[:notice]
  end

  test "should downvote if authenticated" do
    user_mock = mock("user")
    user_mock.stubs(:id).returns("user_123")

    clerk_mock = mock("clerk")
    clerk_mock.stubs(:user_id).returns("user_123")
    clerk_mock.stubs(:user).returns(user_mock)

    ApplicationController.any_instance.stubs(:clerk).returns(clerk_mock)

    post downvote_event_url(@event)
    assert_redirected_to events_path
    assert_equal "Voted", flash[:notice]
  end
end
