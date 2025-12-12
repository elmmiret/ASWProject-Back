class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable,
         :omniauthable, omniauth_providers: [ :google_oauth2 ]

  before_create :generate_api_key

  validates :username,
    presence: true,
    uniqueness: { case_sensitive: false },
    format: {
      with: /\A[a-zA-Z0-9_-]+\Z/,
      message: "Solo puede contener letras, números, guiones bajos o guiones"
    }

  has_one_attached :avatar
  has_one_attached :banner
  has_many :posts, dependent: :destroy
  has_many :comments, dependent: :destroy
  has_many :votes, dependent: :destroy

  has_many :communities, dependent: :destroy

  has_many :subscriptions, dependent: :destroy
  has_many :subscribed_communities, through: :subscriptions, source: :community

  has_many :saves, dependent: :destroy
  has_many :saved_posts, through: :saves, source: :post
  has_many :comment_saves, dependent: :destroy # Links User to the join table
  has_many :saved_comments, through: :comment_saves, source: :comment # Links User directly to the Comments

  def self.from_omniauth(auth)
    where(provider: auth.provider, uid: auth.uid).first_or_create do |user|
      user.email = auth.info.email
      user.password = Devise.friendly_token[0, 20]
      user.full_name = auth.info.name
      user.username = auth.info.name.parameterize.underscore.truncate(15, omission: "").delete("_") + SecureRandom.hex(3)
      user.avatar_url = auth.info.image
      user.posts_count = 0
      user.comments_count = 0
      user.newly_created = true
    end
  end

  def generate_api_key
    self.api_key = SecureRandom.hex(32)
  end

  def self.find_by_api_key(key)
    find_by(api_key: key)
  end

  def newly_created?
    newly_created
  end

  def profile_avatar
    if avatar.attached?
      avatar
    else
      avatar_url
    end
  end

  def profile_banner
    banner
  end
end
