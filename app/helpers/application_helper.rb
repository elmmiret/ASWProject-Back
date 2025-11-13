module ApplicationHelper
  def user_vote_value(votable)
    # Check if user is logged in
    return 0 unless defined?(current_user) && current_user

    # Accesses the votes association and returns the value (1, -1, or 0)
    votable.votes.find_by(user_id: current_user.id)&.value || 0
  end
end
