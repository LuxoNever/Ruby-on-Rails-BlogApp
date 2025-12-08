class Ability
  include CanCan::Ability

  def initialize(user)
    user ||= User.new # guest user

    # Visitantes solo pueden ver artículos publicados
    if user.new_record?
      can :read, Article, published: true
      return
    end

    # Usuarios normales
    if user.user?
      can :read, Article, published: true
      can :create, Article
      can [:read, :update, :destroy], Article, user_id: user.id
      # Pueden publicar/despublicar solo sus propios artículos
      can :publish, Article, user_id: user.id
      can :unpublish, Article, user_id: user.id
    end

    # Moderadores
    if user.moderator?
      can :read, Article
      can :create, Article
      can :update, Article
      can :destroy, Article, user_id: user.id
      can :publish, Article
      can :unpublish, Article
    end

    # Administradores
    if user.admin?
      can :manage, :all
    end
  end
end