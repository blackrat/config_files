# frozen_string_literal: true

$LOAD_PATH.push(File.join(File.dirname(__FILE__), '..', 'lib'))
require 'minitest/autorun'
require 'config_files'
require 'fileutils'
require 'tmpdir'

# Sibling files with the same name (dds.yaml beside dds.yml) must merge
# without crashing, whatever their content.
class LoadRobustnessTest < Minitest::Test
  def setup
    @dir = Dir.mktmpdir('config_files_robust')
    @klass = Class.new do
      include ConfigFiles
    end
    @klass.config_directories(etc: [@dir])
    @klass.dynamic_config_files(:dds)
  end

  def teardown
    FileUtils.rm_rf(@dir)
  end

  def write(name, content)
    File.write(File.join(@dir, name), content)
  end

  def test_identical_yaml_and_yml_merge
    content = "a: 1\nnested:\n  b: 2\n"
    write('dds.yaml', content)
    write('dds.yml', content)

    assert_equal({ 'a' => 1, 'nested' => { 'b' => 2 } }, @klass.dds.to_hash)
  end

  def test_different_yaml_and_yml_merge_with_later_file_winning
    write('dds.yaml', "a: 1\nnested:\n  b: 2\n  c: 3\n")
    write('dds.yml', "a: 2\nnested:\n  b: 20\nx: 9\n")

    assert_equal({ 'a' => 2, 'nested' => { 'b' => 20, 'c' => 3 }, 'x' => 9 }, @klass.dds.to_hash)
  end

  def test_empty_file_contributes_nothing
    write('dds.yaml', "a: 1\n")
    write('dds.yml', '')

    assert_equal({ 'a' => 1 }, @klass.dds.to_hash)
  end

  def test_empty_json_file_contributes_nothing
    write('dds.json', '')
    write('dds.yaml', "a: 1\n")

    assert_equal({ 'a' => 1 }, @klass.dds.to_hash)
  end

  def test_json_whitespace_contributes_nothing
    write('dds.json', " \t\r\n")

    assert_empty(@klass.dds)
  end

  def test_malformed_json_still_raises
    write('dds.json', '  {')

    assert_raises(JSON::ParserError) { @klass.dds }
  end

  def test_comment_only_file_contributes_nothing
    write('dds.yaml', "# placeholder\n")
    write('dds.yml', "a: 1\n")

    assert_equal({ 'a' => 1 }, @klass.dds.to_hash)
  end

  def test_top_level_list_raises_clear_error
    write('dds.yaml', "a: 1\n")
    write('dds.yml', "- x\n- y\n")

    error = assert_raises(ConfigFiles::InvalidConfigError) { @klass.dds }
    assert_includes(error.message, 'dds.yml')
    assert_includes(error.message, 'Array')
  end

  def test_top_level_scalar_raises_clear_error
    write('dds.json', '"just a string"')

    error = assert_raises(ConfigFiles::InvalidConfigError) { @klass.dds }
    assert_includes(error.message, 'dds.json')
    assert_includes(error.message, 'String')
  end

  def test_yaml_anchors_and_aliases_load
    write('dds.yaml', "base: &base\n  host: h\nprod:\n  <<: *base\n  port: 1\n")

    assert_equal({ 'host' => 'h', 'port' => 1 }, @klass.dds[:prod].to_hash)
  end

  def test_yaml_dates_and_times_load
    write('dds.yaml', "day: 2026-12-01\nat: 2026-12-01 10:00:00 +00:00\n")

    assert_equal(Date.new(2026, 12, 1), @klass.dds[:day])
    assert_kind_of(Time, @klass.dds[:at])
  end
end
