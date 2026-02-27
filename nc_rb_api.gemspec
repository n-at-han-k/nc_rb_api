Gem::Specification.new do |spec|
  spec.name          = 'nc_rb_api'
  spec.version       = '0.1.0'
  spec.authors       = ['Nathan']
  spec.summary       = 'Transparent Ruby client for Nextcloud OCS and WebDAV APIs'
  spec.description   = 'Thin Faraday-based client for Nextcloud. Every HTTP call is visible. ' \
                        'OpenAPI specs bundled for runtime introspection via help/params/schema/example.'
  spec.license       = 'MIT'
  spec.required_ruby_version = '>= 3.1'

  spec.files = Dir['lib/**/*.rb', 'lib/**/*.json']

  spec.add_dependency 'base64',            '>= 0.2'
  spec.add_dependency 'faraday',           '~> 2.0'
  spec.add_dependency 'faraday-multipart', '~> 1.0'
  spec.add_dependency 'nokogiri',          '~> 1.15'
  spec.add_dependency 'openapi_parser',    '~> 2.0'

  spec.add_development_dependency 'minitest', '~> 5.0'
  spec.add_development_dependency 'rake',     '~> 13.0'
  spec.add_development_dependency 'vcr',      '~> 6.0'
  spec.add_development_dependency 'webmock',  '~> 3.0'
end
