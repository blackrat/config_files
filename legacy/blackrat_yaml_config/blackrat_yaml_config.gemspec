# frozen_string_literal: true

Gem::Specification.new do |spec|
  spec.name        = 'blackrat_yaml_config'
  spec.version     = '0.1.0'
  spec.authors     = ['Paul McKibbin']
  spec.email       = ['pmckibbin@gmail.com']
  spec.summary     = 'Renamed to config_files. This release only installs config_files.'
  spec.description = 'blackrat_yaml_config has been renamed to config_files ' \
                     '(https://rubygems.org/gems/config_files). This final release depends on ' \
                     'config_files and exists only to point existing users at it. ' \
                     'Replace blackrat_yaml_config with config_files in your Gemfile.'
  spec.homepage    = 'https://github.com/blackrat/config_files'
  spec.license     = 'MIT'
  spec.files       = ['lib/yaml_config.rb', 'README.md']
  spec.require_paths = ['lib']
  spec.required_ruby_version = '>= 2.7.0'

  spec.add_dependency 'config_files', '>= 0.2.2'

  spec.post_install_message = <<~MSG
    blackrat_yaml_config has been renamed to config_files and is no longer maintained.
    Replace `gem 'blackrat_yaml_config'` with `gem 'config_files'` in your Gemfile.
    See https://github.com/blackrat/config_files
  MSG

  spec.metadata['source_code_uri'] = 'https://github.com/blackrat/config_files'
  spec.metadata['rubygems_mfa_required'] = 'true'
end
