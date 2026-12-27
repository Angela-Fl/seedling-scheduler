require "test_helper"

class DemoSessionTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:one)
    @password = "password123456"
    @demo = User.new(email: "demo@seedlingscheduler.com", password: @password, demo: true, confirmed_at: Time.current)
    @demo.save!
  end

  test "login page ends a demo session and shows the form" do
    get demo_path
    assert_redirected_to tasks_path

    get new_user_session_path
    assert_response :success
    assert_select "form[action=?]", user_session_path

    get tasks_path
    assert_redirected_to new_user_session_path, "Demo session should be over"
  end

  test "logging in during a demo session switches to the real account" do
    get demo_path

    post user_session_path, params: { user: { email: @user.email, password: @password } }
    assert_redirected_to tasks_path

    follow_redirect!
    assert_select ".navbar-text", text: @user.email
  end

  test "failed login during a demo session does not return to the demo" do
    get demo_path

    post user_session_path, params: { user: { email: @user.email, password: "wrongpassword" } }
    assert_response :unprocessable_entity

    get tasks_path
    assert_redirected_to new_user_session_path
  end

  test "login page still turns away a signed-in real user" do
    sign_in @user

    get new_user_session_path
    assert_redirected_to tasks_path
    assert_equal "You are already signed in.", flash[:alert]
  end

  test "demo banner offers a way to log in" do
    get demo_path
    follow_redirect!

    assert_select ".alert-info a[href=?]", new_user_session_path
  end

  # These GET links start or end a session, so a hover must never fetch them.
  test "links that change the session opt out of Turbo prefetch" do
    open_signups # so the banner includes the sign-up link

    get root_path
    assert_select "a[href=?]", demo_path, count: 2
    assert_select "a[href=?]:not([data-turbo-prefetch=false])", demo_path, count: 0

    get demo_path
    follow_redirect!
    [ exit_demo_path, new_user_session_path ].each do |path|
      assert_select "a[href=?]", path
      assert_select "a[href=?]:not([data-turbo-prefetch=false])", path, count: 0
    end
  end
end
