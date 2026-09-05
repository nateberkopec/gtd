require 'test_helper'
require_relative '../../../../lib/gtd/email/cli'

class GTD::Email::CLITest < Minitest::Test
  def test_help_displays_usage_by_default
    cli = GTD::Email::CLI.new([])
    output = capture_io { cli.run }.first
    assert_match /gtd-email - Email CLI wrapper/, output
    assert_match /Commands:/, output
  end

  def test_help_command_displays_usage
    cli = GTD::Email::CLI.new(['help'])
    output = capture_io { cli.run }.first
    assert_match /gtd-email - Email CLI wrapper/, output
  end

  def test_read_requires_id
    cli = GTD::Email::CLI.new(['read'])
    assert_raises(GTD::Email::MissingArgument) { cli.run }
  end

  def test_archive_requires_id
    cli = GTD::Email::CLI.new(['archive'])
    assert_raises(GTD::Email::MissingArgument) { cli.run }
  end

  def test_delete_requires_id
    cli = GTD::Email::CLI.new(['delete'])
    assert_raises(GTD::Email::MissingArgument) { cli.run }
  end

  def test_blackhole_requires_id
    cli = GTD::Email::CLI.new(['blackhole'])
    assert_raises(GTD::Email::MissingArgument) { cli.run }

    cli_folder_only = GTD::Email::CLI.new(['blackhole', '--folder', '+SaneNews'])
    assert_raises(GTD::Email::MissingArgument) { cli_folder_only.run }
  end

  def test_read_brief_requires_id
    cli = GTD::Email::CLI.new(['read', '--brief'])
    assert_raises(GTD::Email::MissingArgument) { cli.run }
  end

  def test_brief_message_drops_blank_lines_and_truncates
    cli = GTD::Email::CLI.new(['read', '1', '--brief'])
    body = (["From: a@example.com", "", "Subject: Hi", ""] + (1..50).map { |i| "line #{i}" }).join("\n")

    brief = cli.send(:brief_message, body)
    lines = brief.lines

    assert_equal 41, lines.size
    assert_equal "From: a@example.com\n", lines.first
    assert_equal "Subject: Hi\n", lines[1]
    assert_match /\[\.\.\. 12 more lines; run read without --brief/, lines.last
  end

  def test_brief_message_keeps_short_messages_intact
    cli = GTD::Email::CLI.new(['read', '1', '--brief'])
    assert_equal "one\ntwo", cli.send(:brief_message, "one\n\n\ntwo\n")
  end

  def test_move_requires_id_and_folder
    cli = GTD::Email::CLI.new(['move'])
    assert_raises(GTD::Email::MissingArgument) { cli.run }

    cli_one_arg = GTD::Email::CLI.new(['move', '123'])
    assert_raises(GTD::Email::MissingArgument) { cli_one_arg.run }
  end

  def test_draft_uses_configured_sender_folder_and_saved_id
    cli = GTD::Email::CLI.new(['draft', 'to@example.com', 'Subject', 'Body'])
    capture = ->(*args, **) {
      assert_equal ['himalaya', 'message', 'save', '--folder', 'My Drafts', '--output', 'json'], args[0...-1]
      assert_includes args.last, 'From: from@example.com'
      ['{"id":"42"}', '', Object.new.tap { |status| status.define_singleton_method(:success?) { true } }]
    }
    calls = []
    with_env('GTD_EMAIL_FROM', 'from@example.com') do
      with_env('GTD_EMAIL_DRAFTS_FOLDER', 'My Drafts') do
        Open3.stub(:capture3, capture) { cli.stub(:system, ->(*args) { calls << args; true }) { assert_equal 0, cli.run } }
      end
    end
    assert_equal ['himalaya', 'flag', 'add', '--folder', 'My Drafts', '42', 'draft'], calls.first
  end

  def test_draft_rejects_missing_sender_and_header_injection
    with_env('GTD_EMAIL_FROM', nil) do
      assert_raises(GTD::Email::MissingArgument) { GTD::Email::CLI.new(['draft', 'a@b.c', 's', 'b']).run }
    end
    with_env('GTD_EMAIL_FROM', 'a@b.c') do
      assert_raises(GTD::Email::Error) { GTD::Email::CLI.new(['draft', 'a@b.c', "bad\nsubject", 'b']).run }
    end
  end

  def test_search_requires_query
    cli = GTD::Email::CLI.new(['search'])
    assert_raises(GTD::Email::MissingArgument) { cli.run }
  end

  def test_unknown_command_raises_error
    cli = GTD::Email::CLI.new(['unknown'])
    error = assert_raises(GTD::Email::UnknownCommand) { cli.run }
    assert_equal 'unknown', error.message
  end
end
