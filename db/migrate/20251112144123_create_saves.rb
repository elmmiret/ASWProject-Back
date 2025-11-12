class CreateSaves < ActiveRecord::Migration[8.0]
  def change
    create_table :saves do |t|
      t.references :user, null: false, foreign_key: true
      t.references :savable, polymorphic: true, null: false

      t.timestamps
    end

    add_index :saves, [:user_id, :savable_id, :savable_type], unique: :true, name: 'index_saves_on_user_and_savable'
  end
end
