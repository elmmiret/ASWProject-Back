class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern
  before_action :load_user_saves

  private

    def load_user_saves
      return unless current_user

      @user_saved_post_ids = current_user.saves.pluck(:post_id)
    end

    def apply_post_sorting(scope, default_sort: "new")
      # Define las etiquetas para el desplegable (Dropdown labels)
      @sort_options = {
        "new" => "Más nuevos primero",
        "old" => "Más antiguos primero",
        "top" => "Más votados",
        "comments" => "Más comentados"
      }

      # Coge el parámetro 'sort' de la URL, o usa el valor por defecto (Gets the 'sort' param, or uses default)
      @sort_order = params.fetch(:sort, default_sort)

      # Aplica la consulta a la base de datos según el caso (Applies the query based on the case)
      case @sort_order
      when "new"
        scope.order(created_at: :desc)
      when "old"
        scope.order(created_at: :asc)
      when "top"
        scope.order(score: :desc)
      when "comments"
        scope.order(comments_count: :desc)
      else
        # Si el parámetro 'sort' no es válido, vuelve al por defecto
        @sort_order = default_sort
        scope.order(created_at: :desc)
      end
    end

    def apply_comment_sorting(scope, default_sort: "new")
      @sort_options = {
        "top" => "Más votados",
        "new" => "Más nuevos primero",
        "old" => "Más antiguos primero"
      }

      @sort_order = params.fetch(:sort, default_sort)

      case @sort_order
      when "new"
        scope.order(created_at: :desc)
      when "old"
        scope.order(created_at: :asc)
      when "top"
        scope.order(score: :desc)
      else
        @sort_order = default_sort
        # FIX: Default sort ("new") should order by created_at: :desc
        scope.order(created_at: :desc)
      end
    end
end
