class AddDefaultsToPostsScore < ActiveRecord::Migration[8.0]
  def up
    change_column_default :posts, :score, 0
    change_column_default :posts, :comments_count, 0

    Post.where(score: nil).update_all(score: 0)
    Post.where(comments_count: nil).update_all(comments_count: 0)
  end

  def down
    change_column_default :posts, :score, nil
    change_column_default :posts, :comments_count, nil
  end
end
