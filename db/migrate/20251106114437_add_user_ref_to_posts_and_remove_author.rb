class AddUserRefToPostsAndRemoveAuthor < ActiveRecord::Migration[8.0]
  def change
    
    # esta columna "apunta" a la tabla 'users'
    add_reference :posts, :user, foreign_key: true, index: true

    # mover mis datos antiguos a la nueva estrucutra
    reversible do |dir|
      dir.up do
        puts "Iniciando migración de datos Posts.author -> Posts.user_id"

        Post.find_each do |post|
          author_name = post.read_attribute(:author)

          if author_name.present?
            user = User.find_by(username: author_name) # cambiar username por full_name (si hace falta)

            if user
            post.update_column(:user_id, user.id)
            else
            puts "ADVERTENCIA: No se encontró User para Post #{post.id} (Author: #{author_name})."
            end
          end
        end

        puts "Migración de datos completada."
      end # fin dir.up

      dir.down do 
        puts "Revirtiendo migración Posts.user_id -> Posts.author"
        Post.find_each do |post|
          if post.user_id
            user = User.find(post.user_id)
            post.update_column(:author, user.username)
          end
        end
      end # fin dir.down 
    end # fin reversible

    # Eliminar columna 'author' después de migrar los datos
    puts "Eliminando la columna 'author' de 'posts'."
    remove_column :posts, :author, :string
  end
end
