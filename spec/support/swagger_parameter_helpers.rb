# spec/support/swagger_parameter_helpers.rb

module SwaggerParameterHelpers
  # This block is executed when the module is included into the RSpec example group
  extend ActiveSupport::Concern

  # Methods in 'ClassMethods' become available at the 'describe' or 'path' level
  included do
    extend ClassMethods
  end

  module ClassMethods
    # 🔑 The parameter definition must be a class method to be available in the 'get' or 'path' block.
    def api_key_header(required = true)
      parameter name: 'x-api-key',
                in: :header,
                type: :string,
                description: 'API Key del usuario autenticado.',
                required: required
    end
  end
end
