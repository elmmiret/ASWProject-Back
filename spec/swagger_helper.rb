require 'rails_helper'

RSpec.configure do |config|
  # Specify a root folder where Swagger JSON files are generated
  # NOTE: If you're using the rswag-api to serve Swagger files, you'll need to ensure
  # that it's configured to serve files from the same folder
  config.openapi_root = Rails.root.join('api').to_s

  # Define one or more Swagger documents and provide global metadata for each one
  # When you run the 'rswag:specs:swaggerize' rake task, the complete Swagger will
  # be generated at the provided relative path under swagger_root
  # By default, the operations defined in spec files are added to the first
  # document below. You can override this behavior by adding a swagger_doc tag to the
  # the root example_group in your specs, e.g. describe '...', swagger_doc: 'v2/swagger.json'
  config.openapi_specs = {
    'api.yml' => {
      openapi: '3.0.1',
      info: {
        title: 'API V1',
        version: 'v1'
      },
      paths: {},
      components: {
        securitySchemes: {
          ApiKeyAuth: {
            type: :apiKey,
            name: 'x-api-key',
            in: :header
          }
        },
        schemas: {
          # --- Comment Schema (based on CommentSerializer) ---
          Comment: {
            type: :object,
            properties: {
              id: { type: :integer, description: 'ID único del comentario.', example: 101 },
              content: { type: :string, description: 'Contenido del comentario.', example: '¡Excelente análisis!' },
              created_at: { type: :string, format: :dateTime, description: 'Fecha de creación.' },
              updated_at: { type: :string, format: :dateTime, description: 'Fecha de última actualización.' },
              parent_id: { type: :integer, nullable: true, description: 'ID del comentario padre (nulo si es de primer nivel).', example: 42 },
              score: { type: :integer, description: 'Puntuación total de votos.', example: 15 },
              user: { '$ref' => '#/components/schemas/User', description: 'Autor del comentario.' },
              replies: {
                type: :array,
                description: 'Respuestas anidadas (recursivo).',
                items: { '$ref' => '#/components/schemas/Comment' }
              }
            },
            required: [ :id, :content, :created_at, :updated_at, :score, :user ]
          },

          # --- User Schema (based on UserSerializer or common user attributes) ---
          User: {
            type: :object,
            properties: {
              id: { type: :integer, example: 5 },
              full_name: { type: :string, example: 'John Dough' },
              email: { type: :string, example: 'john@example.com' },
              username: { type: :string, example: 'john_doe' },
              created_at: { type: :string, format: :dateTime },
              updated_at: { type: :string, format: :dateTime }
            },
            required: [ :id, :email, :username ] # Adjust based on your UserSerializer
          }
        }
      },
      servers: [
        {
          url: 'http://{defaultHost}',
          variables: {
            defaultHost: {
              default: 'localhost:3000'
            }
          }
        },
        {
            url: 'https://{defaultHost}',
            variables: {
              defaultHost: {
                default: 'your-app-name.onrender.com'
              }
            }
        }
      ]
    }
  }

  # Specify the format of the output Swagger file when running 'rswag:specs:swaggerize'.
  # The swagger_docs configuration option has the filename including format in
  # the key, this may want to be changed to avoid putting yaml in json files.
  # Defaults to json. Accepts ':json' and ':yaml'.
  config.openapi_format= :yaml
end
