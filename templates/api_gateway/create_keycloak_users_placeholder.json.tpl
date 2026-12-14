{
  "openapi": "3.0.1",
  "info": {
    "title": "${api_name}",
    "version": "placeholder"
  },
  "paths": {
    "/placeholder": {
      "get": {
        "responses": { "default": { "description": "placeholder" } },
        "x-amazon-apigateway-integration": {
          "type": "http_proxy",
          "httpMethod": "GET",
          "uri": "https://www.nationalarchives.gov.uk",
          "payloadFormatVersion": "1.0",
          "connectionType": "INTERNET"
        }
      }
    }
  },
  "servers": [
    {
      "url": "https://example.com",
      "x-amazon-apigateway-endpoint-configuration" : {
        "disableExecuteApiEndpoint": true
      }
    }
  ]
}
