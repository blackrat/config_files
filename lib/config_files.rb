# frozen_string_literal: true

require 'config_files/file_factory'
require 'config_files/loader_factory'
require 'config_files/loaders'
require 'config_files/version'
require 'active_support/core_ext/hash/indifferent_access'
require 'active_support/core_ext/hash/deep_merge'
require 'active_support/core_ext/object/blank'

require 'meta'
require 'yaml'

class NoDirectoryEntry < NoMethodError; end

module ConfigFiles
  # A config file loaded to something other than a hash (a top-level list or
  # scalar), which cannot be merged with its siblings.
  class InvalidConfigError < StandardError; end

  class << self
    def included(base)
      base.class_eval do
        extend ConfigFilesClassMethods
      end
    end
  end

  module ConfigFilesClassMethods
    include Meta
    attr_accessor :directories

    def self.extended(base)
      base.instance_eval do
        self.directories = default_directories
      end
    end

    def any_extension
      '*'
    end

    def config_key
      :etc
    end

    def default_directories
      { etc: ['config', 'etc', '/etc'] }
    end

    def config_directories(*arr)
      self.directories ||= default_directories
      arr.each do |directory_list|
        directory_list.each do |key, value|
          self.directories[key] = value.map { |dir| ::File.expand_path(dir) }
          meta_def("#{key}_dir") { @directories[key] }
        end
      end
    end

    def merged_hash(file)
      all_config_files(file).inject(::HashWithIndifferentAccess.new) do |master, path|
        master.deep_merge(load_hash(path))
      end
    end

    def build_combined(file)
      merged_hash(file)
    end

    def static_config_files(*arr)
      arr.each do |file|
        content = build_combined(file)
        meta_def(file) { content }
      end
    end

    def dynamic_config_files(*arr)
      arr.each do |file|
        meta_def(file) { build_combined(file) }
      end
    end

    alias config_files dynamic_config_files

    private

    # An empty or comment-only file loads as nil or false and contributes nothing.
    def load_hash(path)
      content = FileFactory.call(path)
      return {} if content.nil? || content == false
      return content if content.is_a?(::Hash)

      raise InvalidConfigError,
            "#{path} must contain a mapping at the top level, but it loaded as #{content.class}"
    end

    # Only "<file>.<ext>" where a loader is registered for <ext>. Anything else
    # matching the glob (dds.yaml.save, dds.yaml~, dds.old.yaml) is a stray.
    def directory_listing(directory, file)
      ::Dir.glob(::File.join(directory, "#{file}.*")).select { |path| config_file?(path, file) }.sort
    end

    def config_file?(path, file)
      ::File.basename(path, ::File.extname(path)) == file.to_s && LoaderFactory.registered?(path)
    end

    def first_directory(file, key = config_key)
      self.directories[key]&.detect { |directory| directory_listing(directory, file).presence } || ''
    rescue NoMethodError
      raise NoDirectoryEntry, "Unable to find #{key} in #{self.directories}"
    end

    def files(file, key = config_key)
      directory_listing(first_directory(file, key), file)
    end

    def all_config_files(file, key = config_key)
      return [] unless self.directories && self.directories[key]

      # Collect files by directory, maintaining alphabetical order within each directory
      files_by_directory = []
      self.directories[key].each do |directory|
        if ::File.directory?(directory)
          directory_files = directory_listing(directory, file)
          files_by_directory << directory_files if directory_files.any?
        end
      end

      # Reverse directory order but keep file order within each directory
      files_by_directory.reverse.flatten
    end
  end
end
