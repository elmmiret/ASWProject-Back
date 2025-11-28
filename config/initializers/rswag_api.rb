Rswag::Api.configure do |c|
  # Specify a root folder where Swagger JSON files are located
  # This is used by the Rswag middleware to serve Swagger JSON files
  c.openapi_root = Rails.root.join("app/controllers/api/v1").to_s
end
