# blackrat_yaml_config (renamed)

This gem has been renamed to [config_files](https://rubygems.org/gems/config_files).

Replace this in your Gemfile:

```ruby
gem 'blackrat_yaml_config'
```

with:

```ruby
gem 'config_files'
```

and `require 'yaml_config'` with `require 'config_files'`, and `include YAMLConfig` with
`include ConfigFiles`.

Until you switch, this release keeps old code working: `require 'yaml_config'` loads config_files and
`YAMLConfig` is an alias for `ConfigFiles`. Behaviour differs from 0.0.3 in two ways: a missing file returns
`{}` instead of raising `Errno::ENOENT`, and files are merged across all configured directories and formats
rather than only the first `.yml` found. See the
[config_files README](https://github.com/blackrat/config_files#readme).

## Maintainer notes

This directory is the source of the final `blackrat_yaml_config` release (0.1.0), published only to keep
the old gem name owned and to point its users at `config_files`. It is excluded from the `config_files` gem.

`lib/yaml_config.rb` aliases the old `YAMLConfig` module to `ConfigFiles`, so code that does
`require 'yaml_config'` and `include YAMLConfig` keeps working.

Build from this directory with `gem build blackrat_yaml_config.gemspec`.
