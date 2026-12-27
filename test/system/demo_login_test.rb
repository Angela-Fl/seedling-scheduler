require "application_system_test_case"

class DemoLoginTest < ApplicationSystemTestCase
  # Overrides the method rather than using a setup block: blocks run before the
  # base class's setup method, which is what signs in a user.
  def setup
    super
    sign_out :user
    User.create!(email: "demo@seedlingscheduler.com", password: "password123456", demo: true, confirmed_at: Time.current)
  end

  test "hovering over Try Demo does not start a demo session" do
    visit root_path

    all("a", text: "Try Demo", count: 2).each do |link|
      link.hover
      # Turbo waits 100ms before prefetching. There is no page change to wait
      # for when nothing happens, so allow time for a request to finish.
      sleep 1
    end

    click_on "Log In"

    assert_current_path new_user_session_path
    assert_no_text "You are already signed in"
    assert_field "Email"
  end

  test "someone in the demo can log in to their own account" do
    visit root_path
    first("a", text: "Try Demo").click
    assert_text "You're exploring a demo garden"

    within(".alert-info", text: "demo garden") { click_on "Log in" }
    fill_in "Email", with: users(:one).email
    fill_in "Password", with: "password123456"
    click_button "Log in"

    assert_text "Signed in successfully"
    assert_text users(:one).email
    assert_no_text "You're exploring a demo garden"
  end
end
