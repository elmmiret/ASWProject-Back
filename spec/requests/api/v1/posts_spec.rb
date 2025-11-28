require 'swagger_helper'

RSpec.describe 'api/v1/posts', type: :request do
  path '/api/v1/posts' do
    get('list posts') do
      tags 'Posts'
      produces 'application/json'

      response(200, 'successful') do
        run_test!
      end
    end

    post('create post') do
      tags 'Posts'
      consumes 'multipart/form-data'
      security [ ApiKeyAuth: [] ]
      parameter name: :post, in: :formData, schema: {
        type: :object,
        properties: {
          title: { type: :string },
          content: { type: :string },
          community_id: { type: :string },
          image: { type: :string, format: :binary }
        },
        required: [ 'title', 'community_id' ]
      }

      response(201, 'created') do
        let(:Authorization) { 'valid_api_key' }
        let(:post) { { title: 'My Post', community_id: '1' } }
        run_test!
      end

      response(401, 'unauthorized') do
        let(:Authorization) { 'invalid_api_key' }
        let(:post) { { title: 'My Post' } }
        run_test!
      end
    end
  end

  path '/api/v1/posts/{id}' do
    parameter name: :id, in: :path, type: :string

    get('show post') do
      tags 'Posts'
      produces 'application/json'

      response(200, 'successful') do
        let(:id) { '1' }
        run_test!
      end
    end

    put('update post') do
      tags 'Posts'
      consumes 'application/json'
      security [ ApiKeyAuth: [] ]
      parameter name: :post, in: :body, schema: {
        type: :object,
        properties: {
          title: { type: :string },
          content: { type: :string }
        }
      }

      response(200, 'successful') do
        let(:Authorization) { 'valid_api_key' }
        let(:id) { '1' }
        let(:post) { { title: 'Updated Title' } }
        run_test!
      end
    end

    delete('delete post') do
      tags 'Posts'
      security [ ApiKeyAuth: [] ]

      response(204, 'no content') do
        let(:Authorization) { 'valid_api_key' }
        let(:id) { '1' }
        run_test!
      end
    end
  end
end
