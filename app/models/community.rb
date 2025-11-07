class Community < ApplicationRecord
  belongs_to :user

  has_many :posts, dependent: :destroy

  validates :name, presence: true, uniqueness: true, format: { with: /\A[a-zA-Z0-9_]+\z/, message: "solo puede contener letras, números y guiones bajos" }
  validates :title, presence: false

  has_many :subscriptions, dependent: :destroy
  has_many :members, through: :subscriptions, source: :user

  # para usar el 'name' en la URL (ej. /c/ruby)
  def to_param
    name
  end

end
