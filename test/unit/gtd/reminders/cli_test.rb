require 'test_helper'
require_relative '../../../../lib/gtd/reminders/cli'

class GTD::Reminders::CLITest < Minitest::Test
  def test_help_displays_usage_by_default
    cli = GTD::Reminders::CLI.new([])
    output = capture_io { cli.run }.first
    assert_match /gtd-reminders - Reminders.app CLI wrapper/, output
    assert_match /Commands:/, output
    assert_match /tickler file/, output
  end

  def test_help_command_displays_usage
    cli = GTD::Reminders::CLI.new(['help'])
    output = capture_io { cli.run }.first
    assert_match /gtd-reminders - Reminders.app CLI wrapper/, output
  end

  def test_unknown_command_raises_error
    cli = GTD::Reminders::CLI.new(['unknown'])
    error = assert_raises(GTD::Reminders::UnknownCommand) { cli.run }
    assert_equal 'unknown', error.message
  end

  def test_list_calls_remindctl
    cli = GTD::Reminders::CLI.new(['list'])

    system_calls = []
    cli.stub :system, ->(*args) { system_calls << args; true } do
      cli.run
      assert_equal 1, system_calls.size
      assert_equal ['remindctl', 'show', 'all', '--plain'], system_calls[0]
    end
  end

  def test_list_with_args_passes_them
    cli = GTD::Reminders::CLI.new(['list', 'Work'])

    system_calls = []
    cli.stub :system, ->(*args) { system_calls << args; true } do
      cli.run
      assert_equal ['remindctl', 'list', 'Work', '--plain'], system_calls[0]
    end
  end

  def test_complete_calls_remindctl
    cli = GTD::Reminders::CLI.new(['complete', 'A1B2C3D4'])

    system_calls = []
    cli.stub :system, ->(*args) { system_calls << args; true } do
      cli.run
      assert_equal ['remindctl', 'complete', 'A1B2C3D4'], system_calls[0]
    end
  end

  def test_delete_calls_remindctl
    cli = GTD::Reminders::CLI.new(['delete', 'B2C3D4E5'])

    system_calls = []
    cli.stub :system, ->(*args) { system_calls << args; true } do
      cli.run
      assert_equal ['remindctl', 'delete', 'B2C3D4E5'], system_calls[0]
    end
  end

  def test_edit_calls_remindctl
    cli = GTD::Reminders::CLI.new(['edit', 'C3D4E5F6', '--title', 'New Title'])

    system_calls = []
    cli.stub :system, ->(*args) { system_calls << args; true } do
      cli.run
      assert_equal ['remindctl', 'edit', 'C3D4E5F6', '--title', 'New Title'], system_calls[0]
    end
  end

  def test_edit_with_repeat_only_calls_swift_helper
    cli = GTD::Reminders::CLI.new(['edit', 'C3D4E5F6', '--repeat', 'every 2 weeks on mon'])

    system_calls = []
    cli.stub :system, ->(*args) { system_calls << args; true } do
      assert_equal 0, cli.run
    end

    assert_equal 1, system_calls.size
    assert_equal ['/usr/bin/swift', GTD::Reminders::CLI::REMINDER_TOOL, 'set-recurrence', 'C3D4E5F6', 'FREQ=WEEKLY;INTERVAL=2;BYDAY=MO'], system_calls[0]
  end

  def test_edit_with_title_and_repeat_is_rejected
    cli = GTD::Reminders::CLI.new(['edit', 'C3D4E5F6', '--title', 'Water plants', '--repeat=weekly'])

    error = assert_raises(GTD::Reminders::Error) { cli.run }
    assert_match(/edited separately/, error.message)
  end

  def test_edit_clear_repeat
    cli = GTD::Reminders::CLI.new(['edit', 'C3D4E5F6', '--clear-repeat'])

    system_calls = []
    cli.stub :system, ->(*args) { system_calls << args; true } do
      assert_equal 0, cli.run
    end

    assert_equal [['/usr/bin/swift', GTD::Reminders::CLI::REMINDER_TOOL, 'clear-recurrence', 'C3D4E5F6']], system_calls
  end

  def test_edit_rejects_repeat_with_clear_repeat
    cli = GTD::Reminders::CLI.new(['edit', 'C3D4E5F6', '--repeat', 'daily', '--clear-repeat'])
    error = assert_raises(GTD::Reminders::Error) { cli.run }
    assert_match /either --repeat or --clear-repeat/, error.message
  end

  def test_edit_invalid_repeat_rule_fails_before_any_command
    cli = GTD::Reminders::CLI.new(['edit', 'C3D4E5F6', '--repeat', 'whenever'])

    system_calls = []
    cli.stub :system, ->(*args) { system_calls << args; true } do
      assert_raises(GTD::Reminders::Recurrence::InvalidRule) { cli.run }
    end
    assert_empty system_calls
  end

  def test_repeat_shows_recurrence
    cli = GTD::Reminders::CLI.new(['repeat', 'C3D4E5F6'])

    system_calls = []
    cli.stub :system, ->(*args) { system_calls << args; true } do
      assert_equal 0, cli.run
    end

    assert_equal [['/usr/bin/swift', GTD::Reminders::CLI::REMINDER_TOOL, 'show-recurrence', 'C3D4E5F6']], system_calls
  end

  def test_repeat_requires_stable_id
    cli = GTD::Reminders::CLI.new(['repeat', '2'])
    assert_raises(GTD::Reminders::Error) { cli.run }
  end

  def test_add_repeat_requires_due
    cli = GTD::Reminders::CLI.new(['add', 'Water plants', '--repeat', 'weekly'])
    error = assert_raises(GTD::Reminders::Error) { cli.run }
    assert_match /--repeat requires --due/, error.message
  end

  def test_add_without_fixups_passes_through_to_remindctl
    cli = GTD::Reminders::CLI.new(['add', 'Call mom', '--due', 'tomorrow'])

    system_calls = []
    cli.stub :system, ->(*args) { system_calls << args; true } do
      assert_equal 0, cli.run
    end

    assert_equal [['remindctl', 'add', 'Call mom', '--due', 'tomorrow']], system_calls
  end

  def test_add_with_date_only_due_and_repeat_uses_swift_helper
    cli = GTD::Reminders::CLI.new(['add', 'Water plants', '--due', '2026-09-05', '--repeat', 'every friday'])
    plain_output = "ABCDEF12-3456\tTickler\tfalse\tnone\t2026-09-05\tWater plants\n"

    system_calls = []
    output = nil
    cli.stub :capture_remindctl, ->(*args) { system_calls << ['remindctl', *args]; [plain_output, true] } do
      cli.stub :system, ->(*args) { system_calls << args; true } do
        output = capture_io { assert_equal 0, cli.run }.first
      end
    end

    assert_equal ['remindctl', 'add', '--plain', 'Water plants', '--due', '2026-09-05'], system_calls[0]
    assert_equal ['/usr/bin/swift', GTD::Reminders::CLI::REMINDER_TOOL, 'set-date-only-due', 'ABCDEF12-3456', '2026-09-05'], system_calls[1]
    assert_equal ['/usr/bin/swift', GTD::Reminders::CLI::REMINDER_TOOL, 'set-recurrence', 'ABCDEF12-3456', 'FREQ=WEEKLY;BYDAY=FR'], system_calls[2]
    assert_equal "✓ Water plants [Tickler] — 2026-09-05 (repeats: FREQ=WEEKLY;BYDAY=FR)\n", output
  end

  def test_add_with_repeat_and_timed_due_skips_date_only_fixup
    cli = GTD::Reminders::CLI.new(['add', 'Standup', '--due', 'tomorrow 9am', '--repeat', 'daily', '--json'])
    json_output = '{"id":"ABCDEF12-3456","title":"Standup"}'

    system_calls = []
    output = nil
    cli.stub :capture_remindctl, ->(*args) { system_calls << ['remindctl', *args]; [json_output, true] } do
      cli.stub :system, ->(*args) { system_calls << args; true } do
        output = capture_io { assert_equal 0, cli.run }.first
      end
    end

    assert_equal ['remindctl', 'add', 'Standup', '--due', 'tomorrow 9am', '--json'], system_calls[0]
    assert_equal ['/usr/bin/swift', GTD::Reminders::CLI::REMINDER_TOOL, 'set-recurrence', 'ABCDEF12-3456', 'FREQ=DAILY'], system_calls[1]
    assert_equal 2, system_calls.size
    assert_equal "#{json_output}\n", output
  end

  def test_add_fails_when_swift_helper_fails
    cli = GTD::Reminders::CLI.new(['add', 'Water plants', '--due', '2026-09-05'])

    cli.stub :capture_remindctl, ->(*_args) { ["ABCDEF12\tTickler\tfalse\tnone\t2026-09-05\tWater plants\n", true] } do
      calls = []
      cli.stub :system, ->(*args) { calls << args; calls.length > 1 } do
        error = assert_raises(GTD::Reminders::Error) { cli.run }
        assert_match(/rolled back/, error.message)
        assert_equal ['remindctl', 'delete', 'ABCDEF12', '--force', '--no-input'], calls.last
      end
    end
  end

  def test_extract_repeat
    cli = GTD::Reminders::CLI.new([])

    assert_equal [['Title', '--due', 'x'], 'weekly', false], cli.send(:extract_repeat, ['Title', '--repeat', 'weekly', '--due', 'x'])
    assert_equal [['Title'], 'every 2 weeks', false], cli.send(:extract_repeat, ['Title', '--repeat=every 2 weeks'])
    assert_equal [['--title', 'T'], nil, true], cli.send(:extract_repeat, ['--title', 'T', '--clear-repeat'])
    assert_equal [['Title'], nil, false], cli.send(:extract_repeat, ['Title'])
  end

  def test_lists_calls_remindctl_list
    cli = GTD::Reminders::CLI.new(['lists'])

    system_calls = []
    cli.stub :system, ->(*args) { system_calls << args; true } do
      cli.run
      assert_equal ['remindctl', 'list'], system_calls[0]
    end
  end

  def test_due_calls_remindctl_show_today
    cli = GTD::Reminders::CLI.new(['due'])

    system_calls = []
    cli.stub :system, ->(*args) { system_calls << args; true } do
      cli.run
      assert_equal ['remindctl', 'show', 'today', '--plain'], system_calls[0]
    end
  end

  def test_overdue_calls_remindctl_show_overdue
    cli = GTD::Reminders::CLI.new(['overdue'])

    system_calls = []
    cli.stub :system, ->(*args) { system_calls << args; true } do
      cli.run
      assert_equal ['remindctl', 'show', 'overdue', '--plain'], system_calls[0]
    end
  end

  def test_mutations_reject_unstable_numeric_indices
    %w[edit complete delete].each do |command|
      cli = GTD::Reminders::CLI.new([command, '1'])
      error = assert_raises(GTD::Reminders::Error) { cli.run }
      assert_match(/stable reminder ID prefix/, error.message)
    end
  end

  def test_date_only_detection
    cli = GTD::Reminders::CLI.new([])

    assert cli.send(:date_only?, '2024-01-15')
    refute cli.send(:date_only?, '2024-01-15T10:00:00')
    refute cli.send(:date_only?, 'tomorrow')
    refute cli.send(:date_only?, '01/15/2024')
  end

  def test_extract_due_value
    cli = GTD::Reminders::CLI.new(['add', 'Test', '--due', '2024-01-15'])
    assert_equal '2024-01-15', cli.send(:extract_due_value, cli.instance_variable_get(:@args))

    cli = GTD::Reminders::CLI.new(['add', 'Test', '-d', 'tomorrow'])
    assert_equal 'tomorrow', cli.send(:extract_due_value, cli.instance_variable_get(:@args))

    cli = GTD::Reminders::CLI.new(['add', 'Test'])
    assert_nil cli.send(:extract_due_value, cli.instance_variable_get(:@args))
  end

  def test_detect_output_format
    cli = GTD::Reminders::CLI.new([])

    assert_equal 'json', cli.send(:detect_output_format, ['--json'])
    assert_equal 'plain', cli.send(:detect_output_format, ['--plain'])
    assert_equal 'quiet', cli.send(:detect_output_format, ['--quiet'])
    assert_equal 'standard', cli.send(:detect_output_format, [])
  end

  def test_strip_output_flags
    cli = GTD::Reminders::CLI.new([])

    args = ['add', 'Test', '--json', '--due', '2024-01-15']
    result = cli.send(:strip_output_flags, args)
    assert_equal ['add', 'Test', '--due', '2024-01-15'], result
  end

  def test_command_aliases
    # l for list
    cli = GTD::Reminders::CLI.new(['l'])
    system_calls = []
    cli.stub :system, ->(*args) { system_calls << args; true } do
      cli.run
      assert_equal ['remindctl', 'show', 'all', '--plain'], system_calls[0]
    end

    # c for complete
    cli = GTD::Reminders::CLI.new(['c', 'D4E5F6A7'])
    system_calls = []
    cli.stub :system, ->(*args) { system_calls << args; true } do
      cli.run
      assert_equal ['remindctl', 'complete', 'D4E5F6A7'], system_calls[0]
    end
  end
end
