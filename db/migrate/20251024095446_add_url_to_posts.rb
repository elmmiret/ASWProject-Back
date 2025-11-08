class AddUrlToPosts < ActiveRecord::Migration[8.0]
  def change
    add_column :posts, :url, :string
  end
end
