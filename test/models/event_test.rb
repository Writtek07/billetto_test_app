require "test_helper"

class EventTest < ActiveSupport::TestCase
  def setup
    @event = Event.new(
      title: "Test Event",
      startdate: Time.current,
      enddate: Time.current + 1.hour
    )
  end

  test "should be valid with valid attributes" do
    assert @event.valid?
  end

  test "should be invalid without title" do
    @event.title = nil
    assert_not @event.valid?
    assert_includes @event.errors[:title], "can't be blank"
  end

  test "should be invalid without startdate" do
    @event.startdate = nil
    assert_not @event.valid?
    assert_includes @event.errors[:startdate], "can't be blank"
  end

  test "should be invalid without enddate" do
    @event.enddate = nil
    assert_not @event.valid?
    assert_includes @event.errors[:enddate], "can't be blank"
  end

  test "should be invalid if enddate is before startdate" do
    @event.enddate = @event.startdate - 1.hour
    assert_not @event.valid?
    assert_includes @event.errors[:enddate], "must be after the start date"
  end
end
