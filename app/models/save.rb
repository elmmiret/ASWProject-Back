class Save < ApplicationRecord
  belongs_to :user
  belongs_to :savable, polymorphic: true
end
