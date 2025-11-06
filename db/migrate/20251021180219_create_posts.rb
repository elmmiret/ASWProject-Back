class CreatePosts < ActiveRecord::Migration[8.0]
  def change
    create_table :posts do |t|
      t.string :title
      t.string :community
      t.text :content
      t.integer :score
      t.integer :comments_count
      t.string :author

      t.timestamps
    end
  end
end
