require "test_helper"

class SignupsClosedTest < ActionDispatch::IntegrationTest
  setup do
    User.create!(email: "demo@seedlingscheduler.com", password: "password123456", demo: true, confirmed_at: Time.current)
    ActionMailer::Base.deliveries.clear
  end

  test "sign-ups are closed by default" do
    assert_equal false, Rails.configuration.x.signups_open
  end

  test "posting the sign-up form creates no account and sends no email" do
    [ user_registration_path, "/users.json" ].each do |path|
      assert_no_difference("User.count") do
        post path, params: {
          user: { email: "stranger@example.com", password: "validpassword123", password_confirmation: "validpassword123" }
        }
      end
      assert_redirected_to root_path
    end

    assert_empty ActionMailer::Base.deliveries
  end

  test "the sign-up page redirects home with an explanation" do
    get new_user_registration_path
    assert_redirected_to root_path

    follow_redirect!
    assert_select ".alert", text: /sign-ups are paused/i
  end

  test "no page links to sign-up" do
    [ root_path, new_user_session_path, new_user_password_path, new_user_confirmation_path, new_user_unlock_path ].each do |path|
      get path
      assert_response :success
      assert_select "a[href=?]", new_user_registration_path, { count: 0 }, "#{path} links to sign-up"
    end

    get demo_path
    assert_no_match(/sign up/i, flash[:notice])
    follow_redirect!
    assert_select "a[href=?]", exit_demo_path, count: 0
  end

  test "an old exit-demo link ends the demo and goes home" do
    get demo_path
    get exit_demo_path
    assert_redirected_to root_path

    get tasks_path
    assert_redirected_to new_user_session_path
  end

  test "existing users can still log in and edit their account" do
    post user_session_path, params: { user: { email: users(:one).email, password: "password123456" } }
    assert_redirected_to tasks_path

    get edit_user_registration_path
    assert_response :success
  end

  test "sign-up links return when sign-ups are open" do
    open_signups

    get root_path
    assert_select "a[href=?]", new_user_registration_path, count: 2

    get new_user_registration_path
    assert_response :success

    get demo_path
    get exit_demo_path
    assert_redirected_to new_user_registration_path
  end
end
