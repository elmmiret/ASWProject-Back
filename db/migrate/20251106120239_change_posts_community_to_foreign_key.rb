class ChangePostsCommunityToForeignKey < ActiveRecord::Migration[8.0]
  def change

    # Añadir la nueva columna de referencia
    add_reference :posts, :community, foreign_key: true, index: true

    # Migración de datos (reversible)
    reversible do |dir|
      dir.up do
        Post.find_each do |post|
          # leer valor del string antiguo
          old_community_name = post.read_attribute(:community)

          if old_community_name.present?
            # busca o crea la comunidad
            community = Community.find_or_create_by!(name: old_community_name)

            # actualiza el post con el nuevo id
            post.update_column(:community_id, community.id)
          end
        end
      end

      # lógica 'down' si se quiere revertir
    end

    # Eliminar la columna antigua
    remove_column :posts, :community, :string
  end
end
