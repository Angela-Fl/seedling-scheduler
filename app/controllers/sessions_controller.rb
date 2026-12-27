class SessionsController < Devise::SessionsController
  skip_before_action :authenticate_user!, only: [ :demo ]
  skip_before_action :block_demo_mutations, only: [ :demo, :exit_demo ]

  def demo
    demo_user = User.find_by(email: "demo@seedlingscheduler.com", demo: true)

    if demo_user
      sign_in(demo_user, event: :authentication)
      flash[:notice] = "Welcome to the demo! Explore freely - changes won't save."
      flash[:notice] += " Sign up to create your own garden." if signups_open?
      redirect_to tasks_path
    else
      flash[:alert] = "Demo account not found. Please contact support."
      redirect_to root_path
    end
  end

  def exit_demo
    sign_out(current_user) if current_user&.demo?
    return redirect_to(root_path) unless signups_open?

    redirect_to new_user_registration_path, notice: "Ready to create your own garden? Sign up below!"
  end

  protected

  # Devise turns signed-in visitors away from the login page. Someone in the
  # demo still needs to reach their own account, so end the demo session first.
  #
  # Reads the session through warden.user, not current_user: on create,
  # current_user would also try the submitted credentials and sign them in here.
  def require_no_authentication
    user = warden.user(resource_name)
    sign_out(user) if user&.demo?
    super
  end
end
