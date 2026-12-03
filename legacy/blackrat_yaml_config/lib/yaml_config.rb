# frozen_string_literal: true

warn '[DEPRECATION] blackrat_yaml_config has been renamed to config_files. ' \
     "Use `gem 'config_files'`, `require 'config_files'` and `include ConfigFiles`. " \
     'See https://github.com/blackrat/config_files'
require 'config_files'

# The old gem's module name. `include YAMLConfig` keeps working through config_files.
YAMLConfig = ConfigFiles unless defined?(YAMLConfig)
