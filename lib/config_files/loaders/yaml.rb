# frozen_string_literal: true

require 'date'
require 'yaml'

module ConfigFiles
  module Loaders
    class Yaml
      # Psych 4 (Ruby 3.1+) made load_file safe, which rejects anchors, dates and
      # times that ordinary config files use. safe_load with these options behaves
      # the same on Psych 3.1 and 4.
      PERMITTED_CLASSES = [::Date, ::Time, ::Symbol].freeze

      class << self
        def call(file_name)
          ::YAML.safe_load(::File.read(file_name), permitted_classes: PERMITTED_CLASSES, aliases: true,
                                                   filename: file_name)
        end
      end
    end
  end
end
