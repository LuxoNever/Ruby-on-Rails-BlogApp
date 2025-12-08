class ArticlesController < ApplicationController
  before_action :authenticate_user!, except: [:index, :show]
  before_action :set_article, only: [:show, :edit, :update, :destroy]
  load_and_authorize_resource

  def index
    # Solo mostrar artículos publicados a usuarios no autenticados
    # Usuarios autenticados ven sus borradores también
    if user_signed_in?
      if current_user.admin? || current_user.moderator?
        # Admin y moderadores ven todos los artículos
        @articles = Article.includes(:user).all.order(created_at: :desc)
      else
        # Usuarios normales ven artículos publicados + sus propios borradores
        @articles = Article.includes(:user).where(published: true)
                           .or(Article.where(user_id: current_user.id))
                           .order(created_at: :desc)
      end
    else
      # Visitantes solo ven artículos publicados
      @articles = Article.includes(:user).published.recent
    end
  end

  def show
    # Solo mostrar artículo si está publicado
    # O si el usuario es el dueño/admin/moderador
    unless @article.published? || can?(:manage, @article)
      redirect_to articles_path, alert: 'Este artículo no está disponible.'
    end
  end

  def new
    @article = current_user.articles.new
    # Por defecto, nuevo artículo como borrador
    @article.published = false
  end

  def create
    @article = current_user.articles.new(article_params)
    
    if @article.save
      redirect_to articles_path, notice: 'Artículo guardado exitosamente.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    # Asegurar que solo el dueño/admin/moderador pueda editar
    authorize! :edit, @article
  end

  def update
    if @article.update(article_params)
      redirect_to articles_path, notice: 'Artículo actualizado exitosamente.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @article.destroy
    redirect_to articles_url, notice: 'Artículo eliminado exitosamente.'
  end

  # Acciones adicionales para publicar/despublicar
  def publish
    @article = Article.find(params[:id])
    authorize! :update, @article
    
    if @article.update(published: true)
      redirect_to @article, notice: 'Artículo publicado exitosamente.'
    else
      redirect_to @article, alert: 'No se pudo publicar el artículo.'
    end
  end

  def unpublish
    @article = Article.find(params[:id])
    authorize! :update, @article
    
    if @article.update(published: false)
      redirect_to @article, notice: 'Artículo marcado como borrador.'
    else
      redirect_to @article, alert: 'No se pudo cambiar el estado.'
    end
  end

  private

  def set_article
    @article = Article.find(params[:id])
  end

  def article_params
    # Permitir el campo published según el rol
    if current_user.admin? || current_user.moderator?
      params.require(:article).permit(:title, :content, :published)
    else
      # Usuarios normales no pueden cambiar el estado published directamente
      params.require(:article).permit(:title, :content)
    end
  end
end