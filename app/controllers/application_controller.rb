class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  private

    def apply_post_sorting(scope, default_sort: "new")
      # Define las etiquetas para el desplegable
      @sort_options = {
        "new" => "Más nuevos primero",
        "old" => "Más antiguos primero",
        "top" => "Más votados",
        "comments" => "Más comentados"
      }

      # Coge el parámetro 'sort' de la URL, o usa el valor por defecto
      @sort_order = params.fetch(:sort, default_sort)

      # Aplica la consulta a la base de datos según el caso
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

    def apply_comment_sorting(scope, default_sort: "top")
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
        scope.order(score: :desc)
      end
    end
end

