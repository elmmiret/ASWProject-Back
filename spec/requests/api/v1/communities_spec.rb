require 'swagger_helper'

RSpec.describe 'api/v1/communities', type: :request do

  # Definición de la ruta para la colección de comunidades
  path '/api/v1/communities' do

    # Listar comunidades (index)
    get('Listar todas las comunidades') do
      tags 'Communities'
      produces 'application/json'

      response(200, 'successful') do
        schema type: :array, items: {
          type: :object,
          properties: {
            id: { type: :integer },
            name: { type: :string },
            title: { type: :string },
            description: { type: :string },
            user_id: { type: :integer },
            created_at: { type: :string, format: :date },
            updated_at: { type: :string, format: :date }
          }
        }
        run_test!
      end
    end

    # Crear comunidad (create)
    post('Crear una comunidad') do
      tags 'Communities'
      consumes 'application/json'
      produces 'application/json'
      security [ ApiKeyAuth: [] ] # Autenticación mediante API Key

      parameter name: :community, in: :body, schema: {
        type: :object,
        properties: {
          name: { type: :string, example: 'ruby_devs' },
          title: { type: :string, example: 'Ruby Developers' },
          description: { type: :string, example: 'Comunidad para desarrolladores de Ruby' }
        },
        required: %w[name title]
      }

      response(201, 'community created') do
        let(:user) { create(:user) }
        let(:Authorization) { "Bearer #{ user.api_key}" } 
        let(:community) { { name: 'new_comm', title: 'New Comm', description: 'Desc' } }
        run_test!
      end

      #response(422, 'unauthorized') do
      #  let(:Authorization) { "Bearer #{ user.api_key}" }
      #  let(:community) { { name: 'ruby', title: 'Ruby Community' } }
      #  run_test!
      #end

      response(422, 'unprocessable entity') do
        let(:user) { create(:user) }
        let(:community) { { name: nil } }
        run_test!
      end
    end
  end

  # Definición de la ruta para una comunidad específica
  path '/api/v1/communities/{id}' do
    parameter name: :id, in: :path, type: :string, description: 'Nombre único de la comunidad (ej: ruby)'

    # Ver comunidad (show)
    get('Ver detalles de una comunidad') do
      tags 'Communities'
      produces 'application/json'

      response(200, 'successful') do
        let(:user) { create(:user) }
        let(:comm) { create(:community, user: user) }
        let(:id) { comm.name }
        run_test!
      end

      response(404, 'not found') do
        let(:id) { 'invalid_name' }
        run_test!
      end

      # Actualizar comunidad (update)
      put('Actualizar una comunidad') do
        tags 'Communities'
        consumes 'application/json'
        produces 'application/json'
        security [ ApiKeyAuth: [] ] # Autenticación mediante API Key

        parameter name: :community, in: :body, schema: {
          type: :object,
          properties: {
            title: { type: :string },
            description: { type: :string }
          }
        }

        response(200, 'successful') do
          let(:user) { create(:user) }
          let(:comm) { create(:community, user: user) }
          let(:id) { comm.name }
          let(:community) { { title: 'Updated Title' } }
          run_test!
        end
      end

      # Eliminar comunidad (destroy)
      delete('Eliminar una comunidad') do
        tags 'Communities'
        security [ ApiKeyAuth: [] ] # Autenticación mediante API Key

        response(200, 'successful') do
          let(:user) { create(:user) }
          let(:comm) { create(:community, user: user) }
          let(:id) { comm.name }
          run_test!
        end
      end
    end
  end
end
