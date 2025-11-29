class UserSerializer < ActiveModel::Serializer
  attributes :id, :full_name, :email, :username, :created_at, :updated_at
end
