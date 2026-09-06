require 'test_helper'
require 'tmpdir'
require_relative '../../../../lib/gtd/calendar/cli'

class GTD::Calendar::CLITest < Minitest::Test
  def test_help_displays_usage_by_default
    cli = GTD::Calendar::CLI.new([])
    output = capture_io { cli.run }.first
    assert_match /gtd-calendar - Calendar CLI wrapper/, output
    assert_match /Commands:/, output
    assert_match /Configuration:/, output
  end

  def test_help_command_displays_usage
    cli = GTD::Calendar::CLI.new(['help'])
    output = capture_io { cli.run }.first
    assert_match /gtd-calendar - Calendar CLI wrapper/, output
  end

  def test_list_with_default_days
    cli = GTD::Calendar::CLI.new(['list'])

    system_calls = []
    cli.stub :system, ->(*args) { system_calls << args; true } do
      cli.run

      assert_equal 1, system_calls.size
      assert_equal ['khal', 'list', 'today', '7d'], system_calls[0]
    end
  end

  def test_list_with_custom_days
    cli = GTD::Calendar::CLI.new(['list', '14'])

    system_calls = []
    cli.stub :system, ->(*args) { system_calls << args; true } do
      cli.run

      assert_equal 1, system_calls.size
      assert_equal ['khal', 'list', 'today', '14d'], system_calls[0]
    end
  end

  def test_past_lists_previous_days
    cli = GTD::Calendar::CLI.new(['past', '14'])

    system_calls = []
    Date.stub :today, Date.new(2026, 8, 10) do
      cli.stub :system, ->(*args) { system_calls << args; true } do
        cli.run

        assert_equal 1, system_calls.size
        assert_equal ['khal', 'list', '07/27/2026', '08/10/2026'], system_calls[0]
      end
    end
  end

  def test_today_lists_one_day
    cli = GTD::Calendar::CLI.new(['today'])

    system_calls = []
    cli.stub :system, ->(*args) { system_calls << args; true } do
      cli.run

      assert_equal 1, system_calls.size
      assert_equal ['khal', 'list', 'today', '1d'], system_calls[0]
    end
  end

  def test_tomorrow_lists_one_day
    cli = GTD::Calendar::CLI.new(['tomorrow'])

    system_calls = []
    cli.stub :system, ->(*args) { system_calls << args; true } do
      cli.run

      assert_equal 1, system_calls.size
      assert_equal ['khal', 'list', 'tomorrow', '1d'], system_calls[0]
    end
  end

  def test_add_forwards_arguments_to_interactive_creation
    cli = GTD::Calendar::CLI.new(['add', '--calendar', 'Work'])

    system_calls = []
    cli.stub :system, ->(*args) { system_calls << args; true } do
      cli.run

      assert_equal 1, system_calls.size
      assert_equal ['khal', 'new', '--interactive', '--calendar', 'Work'], system_calls[0]
    end
  end

  def test_add_with_summary
    cli = GTD::Calendar::CLI.new(['new', 'Meeting', 'with', 'team'])

    system_calls = []
    cli.stub :system, ->(*args) { system_calls << args; true } do
      cli.run

      assert_equal 1, system_calls.size
      assert_equal ['khal', 'new', 'Meeting', 'with', 'team'], system_calls[0]
    end
  end

  def test_edit_and_delete_use_noninteractive_adapter_and_return_uid_receipts
    %w[edit delete e d].each do |command|
      cli = GTD::Calendar::CLI.new([command, '--calendar', 'Calendar', '--href', 'test.ics', '--receipt-json'])
      status = Struct.new(:success?).new(true)
      cli.stub :khal_python, '/test/python' do
        Open3.stub :capture3, ->(*args) {
          assert_equal '/test/python', args[0]
          assert_equal({'e' => 'edit', 'd' => 'delete'}.fetch(command, command), args[2])
          assert_equal %w[--calendar Calendar --href test.ics], args[3..]
          ['{"uid":"event-uid"}', '', status]
        } do
          output = capture_io { assert_equal 0, cli.run }.first
          assert_equal 'event-uid', JSON.parse(output.lines.last)['resource_id']
        end
      end
    end
  end

  def test_adapter_failure_does_not_record_success
    cli = GTD::Calendar::CLI.new(%w[delete])
    cli.stub :khal_python, '/test/python' do
      Open3.stub :capture3, ['', 'missing target', Struct.new(:success?).new(false)] do
        GTD::Mutation.stub :record, ->(**) { flunk 'recorded failed mutation' } do
          assert_match /missing target/, assert_raises(GTD::Calendar::Error) { cli.run }.message
        end
      end
    end
  end

  def test_khal_python_resolves_binary_shims_without_running_khal
    Dir.mktmpdir('gtd-khal-shim') do |dir|
      shim = File.join(dir, 'khal')
      python = File.join(dir, 'python3')
      entrypoint = File.join(dir, 'real-khal')
      File.binwrite(shim, "\xCF\xFA\xED\xFE")
      File.write(python, '')
      File.write(entrypoint, "#!#{python}\n")
      File.chmod(0700, shim, python, entrypoint)
      ENV.stub :fetch, dir do
        Open3.stub :capture3, ->(*args) {
          assert_equal %w[mise which khal], args
          ["#{entrypoint}\n", '', Struct.new(:success?).new(true)]
        } do
          assert_equal python, GTD::Calendar::CLI.new([]).send(:khal_python)
        end
      end
    end
  end

  def test_khal_python_reports_unresolvable_shims_as_calendar_errors
    Dir.mktmpdir('gtd-khal-shim') do |dir|
      shim = File.join(dir, 'khal')
      File.binwrite(shim, "\xCF\xFA\xED\xFE")
      File.chmod(0700, shim)
      ENV.stub :fetch, dir do
        [false, true].each do |success|
          Open3.stub :capture3, [shim, '', Struct.new(:success?).new(success)] do
            error = assert_raises(GTD::Calendar::Error) { GTD::Calendar::CLI.new([]).send(:khal_python) }
            assert_match /run mise install/, error.message
          end
        end
        Open3.stub :capture3, ->(*) { raise Errno::ENOENT, 'mise' } do
          assert_raises(GTD::Calendar::Error) { GTD::Calendar::CLI.new([]).send(:khal_python) }
        end
      end
    end
  end

  def test_sync_calendars
    cli = GTD::Calendar::CLI.new(['sync'])

    system_calls = []
    cli.stub :system, ->(*args) { system_calls << args; true } do
      cli.run

      assert_equal 1, system_calls.size
      assert_equal ['vdirsyncer', 'sync'], system_calls[0]
    end
  end

  def test_interactive_calendar
    cli = GTD::Calendar::CLI.new(['interactive'])

    system_calls = []
    cli.stub :system, ->(*args) { system_calls << args; true } do
      cli.run

      assert_equal 1, system_calls.size
      assert_equal ['ikhal'], system_calls[0]
    end
  end

  def test_l_is_alias_for_list
    cli = GTD::Calendar::CLI.new(['l'])

    system_calls = []
    cli.stub :system, ->(*args) { system_calls << args; true } do
      cli.run
      assert_equal ['khal', 'list', 'today', '7d'], system_calls[0]
    end
  end

  def test_unknown_command_raises_error
    cli = GTD::Calendar::CLI.new(['unknown'])
    error = assert_raises(GTD::Calendar::UnknownCommand) { cli.run }
    assert_equal 'unknown', error.message
  end
end
