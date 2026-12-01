# frozen_string_literal: true

$LOAD_PATH.push(File.join(File.dirname(__FILE__), '..', 'lib'))
require 'minitest/autorun'
require 'config_files'
require 'fileutils'
require 'tmpdir'

# Files next to a config file that share its name but are not config files
# (editor backups, saved copies) must not be loaded or merged.
class StrayFilesTest < Minitest::Test
  def setup
    @dir = Dir.mktmpdir('config_files_stray')
    File.write(File.join(@dir, 'dds.yaml'), "current: yes\nshared: new\n")
    @klass = Class.new do
      include ConfigFiles
    end
    @klass.config_directories(etc: [@dir])
    @klass.dynamic_config_files(:dds)
  end

  def teardown
    FileUtils.rm_rf(@dir)
  end

  def write(name, content = "shared: old\nstale: true\n")
    File.write(File.join(@dir, name), content)
  end

  def loaded_names
    @klass.send(:all_config_files, :dds).map { |f| File.basename(f) }
  end

  def test_save_file_beside_yaml_is_ignored
    write('dds.yaml.save')

    assert_equal(['dds.yaml'], loaded_names)
    assert_equal('new', @klass.dds[:shared])
    assert_nil(@klass.dds[:stale])
  end

  def test_common_backup_suffixes_are_ignored
    %w[dds.yaml.bak dds.yaml.orig dds.yaml~ dds.bak dds.txt].each { |name| write(name) }

    assert_equal(['dds.yaml'], loaded_names)
    assert_equal('new', @klass.dds[:shared])
  end

  def test_differently_named_file_with_registered_extension_is_ignored
    write('dds.old.yaml')

    assert_equal(['dds.yaml'], loaded_names)
    assert_equal('new', @klass.dds[:shared])
  end

  def test_every_registered_extension_is_still_loaded
    write('dds.yml', "yml: true\n")
    write('dds.json', '{"json": true}')
    write('dds.conf', "conf=true\n")
    write('dds.ini', "ini=true\n")
    write('dds.xml', '<config><xml>true</xml></config>')

    assert_equal(%w[dds.conf dds.ini dds.json dds.xml dds.yaml dds.yml], loaded_names)
  end

  def test_extension_match_is_case_insensitive
    FileUtils.rm(File.join(@dir, 'dds.yaml'))
    write('dds.YAML', "upper: true\n")

    assert_equal(['dds.YAML'], loaded_names)
  end
end
