class SetDefaultZeroForCounters < ActiveRecord::Migration[8.0]
  def change
    change_column_default :users, :posts_count, from: nil, to: 0
    change_column_default :users, :comments_count, from: nil, to: 0
  end
end
