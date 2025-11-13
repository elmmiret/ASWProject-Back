class UpdateUserFieldsForActiveStorage < ActiveRecord::Migration[8.0]
  def change
    remove_column :users, :banner_url, :string
  end
end
