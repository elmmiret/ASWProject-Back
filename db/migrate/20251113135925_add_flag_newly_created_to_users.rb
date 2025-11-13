class AddFlagNewlyCreatedToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :newly_created, :boolean, default: false, null: false
  end
end
