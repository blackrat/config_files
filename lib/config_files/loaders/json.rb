# frozen_string_literal: true

require 'json'

module ConfigFiles
  module Loaders
    class Json
      class << self
        def call(file_name, object_class: ::Hash)
          content = ::File.read(file_name)
          content = '{}' if content.b.match?(/\A[ \t\r\n]*\z/)
          ::JSON.parse(content, object_class: object_class)
        end
      end
    end
  end
end
