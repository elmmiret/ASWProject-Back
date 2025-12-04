require 'rails_helper'
require 'swagger_helper'

RSpec.describe 'Comments API', type: :request do
  # --- SETUP: Definición de variables necesarias para el test ---
  let(:user) { FactoryBot.create(:user) }
  let(:api_key) { user.api_key }
  let(:community) { FactoryBot.create(:community, user: user) }
  let(:post_record) { FactoryBot.create(:post, user: user, community: community) }
  let(:post_id) { post_record.id }
  let(:valid_comment_params) do
    { comment: { content: "Este es un comentario de prueba.", parent_id: "" } }
  end

  path '/api/v1/posts/{post_id}/comments' do
    # --- DOCUMENTACIÓN (Rswag Metadata) ---
    parameter name: :post_id, in: :path, type: :string, description: 'ID del Post al que pertenece el comentario.'

    get 'Lista de comentarios de un post' do
      tags 'Comments'
      consumes 'application/json'
      produces 'application/json'
      api_key_header(false)

      response 200, 'Lista de comentarios encontrada y retornada' do
        schema type: :object,
          properties: {
            comments: {
              type: :array,
              description: 'Lista de comentarios de primer nivel',
              items: {
                '$ref' => '#/components/schemas/Comment'
              }
            }
          },
          required: [ 'comments' ]

        before { FactoryBot.create_list(:comment, 2, post: post_record) }

        run_test! do
          expect(response).to have_http_status(:ok)
          expect(json_response['comments'].count).to eq(2)
        end
      end

      response 404, 'Post no encontrado' do
        let(:post_id) { 99999 }

        schema type: :object,
          properties: {
            error: { type: :string, example: "Post not found" }
          },
          required: [ 'error' ]

        run_test! do
          expect(response).to have_http_status(:not_found)
          expect(json_response['error']).to eq("Post not found")
        end
      end
    end

    post 'Crea un comentario' do
      tags 'Comments'
      consumes 'application/json'
      produces 'application/json'
      security [ { ApiKeyAuth: [] } ]

      # Metadata para describir el cuerpo de la petición (schema)
      api_key_header(true)
      parameter name: :comment, in: :body, schema: {
        type: :object,
        properties: {
          comment: {
            type: :object,
            properties: {
              content: { type: :string, description: 'Contenido del comentario (obligatorio)' },
              parent_id: { type: :integer, nullable: true, description: 'ID del comentario padre (opcional, para respuestas)' }
            },
            required: [ 'content' ]
          }
        },
        required: [ 'comment' ]
      }

      # --- TEST 1: Creación exitosa (Código 201) ---
      response '201', 'Comentario creado exitosamente' do
        schema type: :object,
          properties: {
            comment: {
              '$ref' => '#/components/schemas/Comment'
            }
          }
        let(:comment) { valid_comment_params }
        let(:'x-api-key') { api_key }

        run_test! do
          expect(Comment.count).to eq(1)
          expect(json_response['comment']['content']).to eq(valid_comment_params[:comment][:content])
          expect(json_response['comment']['parent_id']).to eq(nil)
          expect(Comment.last.user).to eq(user)
          expect(Comment.last.post).to eq(post_record)
        end
      end

      # --- TEST 2: Falla por falta de contenido (Código 422) ---
      response '422', 'Faltan parámetros o son inválidos' do
        let(:comment) { {} } # Contenido vacío
        let(:'x-api-key') { api_key }

        run_test! do
          expect(response).to have_http_status(:unprocessable_content)
          expect(json_response).to have_key('errors')
          expect(json_response['errors']).to include("param is missing or the value is empty or invalid: comment")
        end
      end

      # --- TEST 3: Falla por Post no encontrado (Código 404) ---
      response '404', 'Post no encontrado' do
        let(:post_id) { 0 } # Usamos un ID que no existe
        let(:comment) { valid_comment_params }
        let(:'x-api-key') { api_key }

        run_test! do
          expect(json_response['error']).to eq("Post not found")
        end
      end

      # --- TEST 4: Falla por autenticación (Código 401) ---
      response '401', 'No autorizado (API Key faltante o inválida)' do
        let(:comment) { valid_comment_params }
        let(:'x-api-key') { 'clave_invalida_o_vacia' } # Se envía una clave inválida

        run_test! do
          expect(response).to have_http_status(:unauthorized)
        end
      end

      # --- TEST 5: Falla por falta de cabecera de autorización (Código 401) ---
      response '401', 'No autorizado (falta cabecera x-api-key)' do
        let(:comment) { valid_comment_params }
        let(:'x-api-key') { nil } # No se envía cabecera de autorización

        run_test! do
          expect(response).to have_http_status(:unauthorized)
        end
      end
    end
  end

  path '/api/v1/comments/{id}' do
    parameter name: :id, in: :path, type: :string, description: 'ID del comentario.'

    get 'Mostrar un comentario' do
      tags 'Comments'
      consumes 'application/json'
      produces 'application/json'
      security [ { ApiKeyAuth: [] } ]
      api_key_header(false)

      response '200', 'Comentario encontrado' do
        schema type: :object,
          properties: {
            comment: {
              '$ref' => '#/components/schemas/Comment'
            }
          }

        let!(:existing_comment) { FactoryBot.create(:comment, post: post_record, user: user) }
        let(:id) { existing_comment.id }
        let(:'x-api-key') { api_key }

        run_test! do
          expect(response).to have_http_status(:ok)
          expect(json_response['comment']['content']).to eq('This is a test comment.')
        end
      end

      response '404', 'Commetario no encontrado' do
        schema type: :object,
          properties: {
            error: { type: :string, example: "Comment not found" }
          }

        let(:id) { -1 }
        let(:'x-api-key') { api_key }

        run_test! do
          expect(response).to have_http_status(:not_found)
          expect(json_response['error']).to eq("Comment not found")
        end
      end
    end

    patch 'Editar un comentario' do
      tags 'Comments'
      consumes 'application/json'
      produces 'application/json'
      security [ { ApiKeyAuth: [] } ]
      api_key_header(true)
      parameter name: :comment, in: :body, schema: {
        type: :object,
        properties: {
          comment: {
            type: :object,
            properties: {
              content: { type: :string, description: 'Nuevo contenido del comentario (obligatorio)' }
            },
            required: [ 'content' ]
          }
        },
        required: [ 'comment' ]
      }

      response '200', 'Comentario actualizado exitosamente' do
        schema type: :object,
          properties: {
            comment: {
              '$ref' => '#/components/schemas/Comment'
            }
          }
        let!(:existing_comment) { FactoryBot.create(:comment, post: post_record, user: user) }
        let(:id) { existing_comment.id }
        let(:comment) { { comment: { content: 'Contenido Actualizado' } } }
        let(:'x-api-key') { api_key }

        run_test! do
          expect(response).to have_http_status(:ok)
          expect(json_response['comment']['content']).to eq('Contenido Actualizado')
          expect(Comment.last.content).to eq('Contenido Actualizado')
        end
      end

      response '422', 'Faltan parámetros o son inválidos (Comment vacío)' do
        schema type: :object,
          properties: {
            errors: { type: :array, items: { type: :string } }
          }
        let!(:existing_comment) { FactoryBot.create(:comment, post: post_record, user: user) }
        let(:id) { existing_comment.id }
        let(:comment) { { comment: {} } }
        let(:'x-api-key') { api_key }

        run_test! do
          expect(response).to have_http_status(:unprocessable_content)
          expect(json_response).to have_key('errors')
          expect(json_response['errors']).to include("param is missing or the value is empty or invalid: comment")
        end
      end

      response '422', 'Contenido no procesable (Contenido vacío)' do
        schema type: :object,
          properties: {
            errors: { type: :array, items: { type: :string } }
          }
        let!(:existing_comment) { FactoryBot.create(:comment, post: post_record, user: user) }
        let(:id) { existing_comment.id }
        let(:comment) { { comment: { content: '' } } }
        let(:'x-api-key') { api_key }

        run_test! do
          expect(response).to have_http_status(:unprocessable_content)
          expect(json_response).to have_key('errors')
          expect(json_response['errors']).to include("Content no puede estar en blanco")
        end
      end

      response '403', 'Prohibido (Usuario no es el dueño del comentario)' do
        schema type: :object,
          properties: {
            error: { type: :string, example: "Forbidden" }
          }

        let(:other_user) { FactoryBot.create(:user) }
        let!(:existing_comment) { FactoryBot.create(:comment, post: post_record, user: other_user) }
        let(:id) { existing_comment.id }
        let(:comment) { { comment: { content: 'Mi comentario' } } }
        let(:'x-api-key') { api_key }

        run_test! do
          expect(response).to have_http_status(:forbidden)
          expect(json_response['error']).to include("Forbidden")
        end
      end

      response '404', 'Commetario no encontrado' do
        schema type: :object,
          properties: {
            error: { type: :string, example: "Comment not found" }
          }

        let(:id) { -1 }
        let(:comment) { valid_comment_params }
        let(:'x-api-key') { api_key }

        run_test! do
          expect(response).to have_http_status(:not_found)
          expect(json_response['error']).to eq("Comment not found")
        end
      end
    end

    delete 'Eliminar un comentario' do
      tags 'Comments'
      consumes 'application/json'
      produces 'application/json'
      security [ { ApiKeyAuth: [] } ]
      api_key_header(true)

      let!(:existing_comment) { FactoryBot.create(:comment, post: post_record, user: user) }

      response '204', 'Comentario eliminaddo' do
        let(:id) { existing_comment.id }
        let(:'x-api-key') { api_key }

        run_test! do
          expect(response).to have_http_status(:no_content)
        end
      end

      response '403', 'Prohibido (Usuario no es el dueño del comentario)' do
        schema type: :object,
          properties: {
            error: { type: :string, example: "Forbidden" }
          }

        let(:other_user) { FactoryBot.create(:user) }
        let!(:other_comment) { FactoryBot.create(:comment, post: post_record, user: other_user) }
        let(:id) { other_comment.id }
        let(:'x-api-key') { api_key }

        run_test! do
          expect(response).to have_http_status(:forbidden)
          expect(json_response['error']).to include("Forbidden")
        end
      end

      response '404', 'Commetario no encontrado' do
        schema type: :object,
          properties: {
            error: { type: :string, example: "Comment not found" }
          }
        let(:id) { -1 }
        let(:'x-api-key') { api_key }

        run_test! do
          expect(response).to have_http_status(:not_found)
          expect(json_response['error']).to eq("Comment not found")
        end
      end
    end
  end

  # Método auxiliar para parsear la respuesta JSON
  def json_response
    JSON.parse(response.body)
  end
end
