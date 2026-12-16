class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :rememberable, :validatable

  has_many :health_records, dependent: :destroy
  has_many :medical_checkups, dependent: :destroy
  has_many :checkup_results, through: :medical_checkups

  validates :name, presence: true, length: { maximum: 255 }
end
