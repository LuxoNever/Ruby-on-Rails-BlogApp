class User < ApplicationRecord
  enum :role, { user: 0, moderator: 1, admin:   2 }
  
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable
         
  has_many :articles, dependent: :destroy
  
  validates :email, presence: true, uniqueness: { case_sensitive: false }
  before_validation :set_default_role, on: :create

  private

  def set_default_role
    self.role ||= :user
  end
end