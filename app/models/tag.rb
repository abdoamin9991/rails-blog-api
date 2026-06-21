class Tag < ApplicationRecord
  before_validation { self.name = name&.downcase&.strip }
  validates :name, presence: true, uniqueness: true
  has_many :taggings, dependent: :destroy
  has_many :posts, through: :taggings
end
