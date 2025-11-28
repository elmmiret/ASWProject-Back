require 'swagger_helper'

RSpec.describe 'api/v1/communities', type: :request do
  path '/api/v1/communities' do
    get('list communities') do
      tags 'Communities'
      produces 'application/json'

      response(200, 'successful') do
        after do |example|
          example.metadata[:response][:content] = {
            'application/json' => {
              example: JSON.parse(response.body, symbolize_names: true)
            }
          }
        end
        run_test!
      end
    end

    post('create community') do
      tags 'Communities'
      consumes 'application/json'
      security [ ApiKeyAuth: [] ]
      parameter name: :community, in: :body, schema: {
        type: :object,
        properties: {
          name: { type: :string },
          title: { type: :string },
          description: { type: :string }
        },
        required: [ 'name', 'title' ]
      }

      response(201, 'created') do
        let(:Authorization) { 'valid_api_key' }
        let(:community) { { name: 'ruby', title: 'Ruby Community', description: 'All about Ruby' } }
        run_test!
      end

      response(401, 'unauthorized') do
        let(:Authorization) { 'invalid_api_key' }
        let(:community) { { name: 'ruby', title: 'Ruby Community' } }
        run_test!
      end

      response(422, 'unprocessable entity') do
        let(:Authorization) { 'valid_api_key' }
        let(:community) { { name: '' } }
        run_test!
      end
    end
  end

  path '/api/v1/communities/{id}' do
    parameter name: :id, in: :path, type: :string

    get('show community') do
      tags 'Communities'
      produces 'application/json'

      response(200, 'successful') do
        let(:id) { 'ruby' }
        run_test!
      end

      response(404, 'not found') do
        let(:id) { 'invalid' }
        run_test!
      end
    end
  end
end
