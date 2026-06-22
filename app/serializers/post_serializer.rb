class PostSerializer < ActiveModel::Serializer
  attributes :id, :title, :body
  has_many :tags
end
