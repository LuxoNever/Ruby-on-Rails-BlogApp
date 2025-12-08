class AddPublishedToArticles < ActiveRecord::Migration[7.0]
  def change
    add_column :articles, :published, :boolean, default: false
    
    add_index :articles, :published
    # Si quieres que todos los artículos existentes se marquen como publicados
    # Article.update_all(published: true)
  end
end