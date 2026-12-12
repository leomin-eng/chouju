class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :rememberable, :validatable

  has_many :health_records, dependent: :destroy

  validates :name, presence: true, length: { maximum: 255 }
end
