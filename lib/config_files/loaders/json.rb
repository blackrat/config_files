# frozen_string_literal: true

require 'json'

module ConfigFiles
  module Loaders
    class Json
      class << self
        def call(file_name, object_class: ::Hash)
          ::JSON.parse(::File.read(file_name), object_class: object_class)
        end
      end
    end
  end
end
