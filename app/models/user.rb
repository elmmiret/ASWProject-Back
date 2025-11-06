class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable,
         :omniauthable, omniauth_providers: [ :google_oauth2 ]

#---------------- INICIO DE LAS ASOCIACIONES ---------------------

# ---------------Asociaciones para las subscripciones

# usuario puede tener muchas subscriptions y, si éste se elimina, éstas también
has_many :subscriptions, dependent: :destroy
# usuario tiene muchas comunidades suscritas (a través de through) (a través de la asociación community)
has_many :subscribed_communities, through: :subscriptions, source: :community

has_many :subscribed_posts, through: :subscribed_communities, source: :posts

# ---------------Asociación a los posts de las comunidades suscritas

# permite hacer current_user.posts para ver todos los posts creados por ese usuario
has_many :posts, dependent: :destroy

  def self.from_omniauth(auth)
    where(provider: auth.provider, uid: auth.uid).first_or_create do |user|
      user.email = auth.info.email
      user.password = Devise.friendly_token[0, 20]
      user.full_name = auth.info.name
      user.username = auth.info.name
      user.avatar_url = auth.info.image
      user.posts_count = 0
      user.comments_count = 0
    end
  end
end
