class Article < ApplicationRecord
  belongs_to :user
  
  # Configurar el campo published con un valor por defecto
  attribute :published, :boolean, default: false
  
  # Validaciones
  validates :title, presence: true, length: { minimum: 5, maximum: 255 }
  validates :content, presence: true, length: { minimum: 10 }
  
  # Scopes útiles
  scope :published, -> { where(published: true) }
  scope :drafts, -> { where(published: false) }
  scope :by_user, ->(user) { where(user_id: user.id) }
  scope :recent, -> { order(created_at: :desc) }
  
  # Métodos de conveniencia
  def draft?
    !published
  end
  def previous
    Article.where("id < ?", id).order(id: :desc).first
  end

  def next
    Article.where("id > ?", id).order(id: :asc).first
  end
  
  def publish!
    update(published: true)
  end
  
  def unpublish!
    update(published: false)
  end
  # Para usar en formularios
  def status
    published? ? 'Publicado' : 'Borrador'
  end
end

