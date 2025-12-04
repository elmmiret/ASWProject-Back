class UserSerializer < ActiveModel::Serializer
  attributes :id, :full_name, :email, :username, :bio, :created_at, :updated_at
end
