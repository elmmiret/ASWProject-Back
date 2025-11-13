class CreateCommentSaves < ActiveRecord::Migration[7.1]
  def change
    create_table :comment_saves do |t|
      t.references :user, null: false, foreign_key: true
      t.references :post, null: false, foreign_key: true
      t.references :comment, null: false, foreign_key: true

      t.timestamps

      t.index [ :user_id, :comment_id ], unique: true
    end
  end
end
