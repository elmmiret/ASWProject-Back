class AddCountersToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :posts_count, :integer
    add_column :users, :comments_count, :integer
  end
end
