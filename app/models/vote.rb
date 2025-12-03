class Vote < ApplicationRecord
  belongs_to :user
  belongs_to :votable, polymorphic: true

  # Ensures value is either 1 (up) or -1 (down).
  validates :value, inclusion: { in: [ -1, 1 ] }

  def self.handle_vote_for(votable:, user:, new_value:)
    vote = votable.votes.find_by(user: user)
    if vote
      if vote.value == new_value
        # Case 1: Already voted in this direction (UNDO)
        vote.destroy!
        action = :destroyed
      else
        # Case 2: Voted in the opposite direction (FLIP)
        vote.update!(value: new_value)
        action = :flipped
      end
    else
      # Case 3: No previous vote (CREATE)
      votable.votes.create!(user: user, value: new_value)
      action = :created
    end
    { status: :success, action: action, new_value: new_value }
  end

  after_create { update_votable_score(self.value) }

  after_update do
    if saved_change_to_value?
      old_value = saved_change_to_value[0]
      new_value = self.value
      difference = new_value - old_value
      update_votable_score(difference)
    end
  end

  after_destroy { update_votable_score(-self.value) }

  private

  def update_votable_score(change)
    # The votable (Post or Comment) increments/decrements its score column
    # by the change amount (e.g., 1, -1, 2, or -2).
    votable.update_column(:score, votable.score + change)
  end
end
