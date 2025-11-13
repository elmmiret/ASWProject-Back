class CreateVotes < ActiveRecord::Migration[7.1]
      def change
        create_table :votes do |t|
          t.references :user, null: false, foreign_key: true
          # Polymorphic association
          t.references :votable, polymorphic: true, null: false

          # ADDED: default: 0
          t.integer :value, default: 0

          t.timestamps
        end

        # CRITICAL: Ensures a user can only vote on a specific votable item once
        add_index :votes, [ :user_id, :votable_id, :votable_type ], unique: true
      end
end
