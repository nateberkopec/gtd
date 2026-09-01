require 'test_helper'
require_relative '../../../../lib/gtd/read_review/cli'

class GTD::ReadReview::CLITest < Minitest::Test
  def test_help_displays_usage_by_default
    cli = GTD::ReadReview::CLI.new([])
    output = capture_io { cli.run }.first
    assert_match %r{gtd-read-review - Save read/review material to Matter}, output
    assert_match /Commands:/, output
  end

  def test_help_command_displays_usage
    cli = GTD::ReadReview::CLI.new(['help'])
    output = capture_io { cli.run }.first
    assert_match %r{gtd-read-review - Save read/review material to Matter}, output
  end

  def test_add_requires_url
    cli = GTD::ReadReview::CLI.new(['add'])
    assert_raises(GTD::ReadReview::MissingURL) { cli.run }
  end

  def test_add_url_saves_to_matter_queue
    url = 'https://example.com/article?foo=bar&baz=qux'
    cli = GTD::ReadReview::CLI.new(['add', url])

    system_calls = []
    cli.stub :system, ->(*args) { system_calls << args; true } do
      assert_equal 0, cli.run
    end

    assert_equal [
      ['matter', 'items', 'save', '--url', url, '--status', 'queue', '--plain']
    ], system_calls
  end

  def test_returns_failure_when_matter_fails
    cli = GTD::ReadReview::CLI.new(['add', 'https://example.com'])

    cli.stub :system, ->(*) { false } do
      assert_equal 1, cli.run
    end
  end

  def test_save_is_alias_for_add
    cli = GTD::ReadReview::CLI.new(['save', 'https://example.com'])

    cli.stub :system, ->(*) { true } do
      assert_equal 0, cli.run
    end
  end

  def test_unknown_command_raises_error
    cli = GTD::ReadReview::CLI.new(['unknown'])
    error = assert_raises(GTD::ReadReview::UnknownCommand) { cli.run }
    assert_equal 'unknown', error.message
  end
end
