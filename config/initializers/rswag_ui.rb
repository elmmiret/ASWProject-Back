Rswag::Ui.configure do |c|
  # List the Swagger endpoints that you want to be documented through the swagger-ui
  # The first argument is the path (absolute or relative to the UI host) to the corresponding
  # endpoint and the second is a title that will be displayed in the document selector
  # NOTE: If you're using the rswag-api to serve this endpoint, you should include the
  # 'rswag-api' engine in your routes.rb
  c.openapi_endpoint "/api-docs/v1/swagger.json", "API V1 Docs"
end
