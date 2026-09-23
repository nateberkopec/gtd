require 'date'
require 'json'
require 'open3'
require_relative '../mutation'

module GTD
  module Calendar
    class Error < StandardError; end
    class UnknownCommand < Error; end

    class CLI
      MUTATIONS = %w[add new create edit e delete d].freeze
      HELP_TEXT = <<~HELP
        gtd-calendar - Calendar CLI wrapper (khal + vdirsyncer)

        Commands:
          list [DAYS]       List upcoming events (default: 7 days)
          past [DAYS]       List past events (default: 7 days)
          today             List today's events
          tomorrow          List tomorrow's events
          add               Add an event interactively
          new SUMMARY       Quick add event (khal's locale date syntax; prefer create)
          create            Create an exact event without prompts (JSON)
            --calendar NAME --summary TEXT --start ISO --end ISO [--timezone IANA]
            [--description TEXT] [--location TEXT] [--allow-managed]
            Timed: --start 2026-09-30T14:50 --end 2026-09-30T15:30 --timezone Asia/Tokyo
            All-day: --start 2026-09-30 --end 2026-09-30 (end inclusive)
          calendars         Discover exact calendar names and write restrictions (JSON)
          events            List event targets (JSON): --calendar NAME --from DATE --to DATE
                            --to is exclusive; dates use the configured local timezone
          show              Read master event (JSON): --calendar NAME --href HREF
          edit              Edit exact event without prompts
          delete            Delete exact event without prompts
            --calendar NAME --href HREF --uid UID --expect-etag ETAG --scope single|series
            --allow-managed   Only after user approval for Schedule or Nate (Speedshop)
            edit fields: --summary TEXT --description TEXT --location TEXT
                         --start ISO --end ISO [--timezone IANA]
                         --rrule RULE (replace an existing series recurrence rule)
            Timed edits require --timezone; offsets must match it.
            Ambiguous/nonexistent local times are rejected, even with explicit offsets.
            All-day YYYY-MM-DD
            end dates are inclusive. Both start and end are required for time changes.
            Recurring mutations require series scope; occurrence-only changes are unsupported.
            Series edits change the master; existing exception overrides remain unchanged.
            Recurrence rules are preserved unless --rrule is supplied.
            calendars/events/show/edit/delete accept --config PATH (existing khal format).
          sync              Sync calendars with server (vdirsyncer)
          interactive       Open interactive calendar (ikhal)

        Configuration:
          khal config: ~/.config/khal/config
          vdirsyncer config: ~/.config/vdirsyncer/config
      HELP

      def initialize(argv)
        argv = argv.dup
        @receipt_json = !!argv.delete('--receipt-json')
        @command = argv[0]
        @args = argv[1..]
        ensure_path_includes_local_bin
      end

      def run
        if @args&.any? { |arg| %w[--help -h].include?(arg) }
          puts HELP_TEXT
          return 0
        end
        result = case @command
        when 'list', 'l'
          list_events
        when 'past'
          past_events
        when 'today'
          today_events
        when 'tomorrow'
          tomorrow_events
        when 'add'
          interactive_add
        when 'new'
          add_event
        when 'calendars', 'events', 'show', 'create', 'edit', 'e', 'delete', 'd'
          adapter_command
        when 'sync', 's'
          sync_calendars
        when 'interactive', 'i', 'ikhal'
          interactive_calendar
        when 'help', '-h', '--help', nil
          puts HELP_TEXT
          0
        else
          raise UnknownCommand, @command
        end
        GTD::Mutation.record(tool: 'calendar', action: @command, resource_type: 'event', resource_id: @mutation_resource_id, print: @receipt_json) if result.zero? && MUTATIONS.include?(@command)
        result
      end

      private

      def ensure_path_includes_local_bin
        local_bin = File.expand_path('~/.local/bin')
        ENV['PATH'] = "#{ENV['PATH']}:#{local_bin}" unless ENV['PATH'].include?(local_bin)
      end

      def list_events
        days = @args[0] || '7'
        result = system('khal', 'list', 'today', "#{days}d")
        result ? 0 : 1
      end

      def past_events
        days = Integer(@args[0] || '7')
        start_date = (Date.today - days).strftime('%m/%d/%Y')
        end_date = Date.today.strftime('%m/%d/%Y')
        result = system('khal', 'list', start_date, end_date)
        result ? 0 : 1
      end

      def today_events
        result = system('khal', 'list', 'today', '1d')
        result ? 0 : 1
      end

      def tomorrow_events
        result = system('khal', 'list', 'tomorrow', '1d')
        result ? 0 : 1
      end

      def interactive_add
        system('khal', 'new', '--interactive', *@args) ? 0 : 1
      end

      def add_event
        system('khal', 'new', *@args) ? 0 : 1
      end

      def adapter_command
        command = {'e' => 'edit', 'd' => 'delete'}.fetch(@command, @command)
        helper = File.expand_path('adapter.py', __dir__)
        output, error, status = Open3.capture3(khal_python, helper, command, *@args)
        raise Error, error.strip unless status.success?

        result = JSON.parse(output)
        @mutation_resource_id = result['uid'] if result.is_a?(Hash)
        puts output
        0
      rescue JSON::ParserError
        raise Error, 'Calendar adapter returned invalid JSON; verify the event before retrying'
      end

      # mise's pinned khal entrypoint identifies the environment that owns its libraries.
      def khal_python
        executable = ENV.fetch('PATH').split(File::PATH_SEPARATOR).map { |dir| File.join(dir, 'khal') }
                        .find { |path| File.file?(path) && File.executable?(path) }
        raise Error, 'khal is missing; run mise install' unless executable

        interpreter = python_shebang(executable)
        return interpreter if interpreter

        # mise-action can put binary shims on PATH rather than Python entrypoints.
        output, _error, status = Open3.capture3('mise', 'which', 'khal')
        interpreter = python_shebang(output.strip) if status.success?
        return interpreter if interpreter

        raise Error, 'Cannot locate pinned khal Python; run mise install, then mise exec -- tools/gtd-calendar COMMAND'
      rescue SystemCallError, IOError
        raise Error, 'Cannot locate pinned khal Python; run mise install, then mise exec -- tools/gtd-calendar COMMAND'
      end

      def python_shebang(executable)
        return unless File.file?(executable) && File.executable?(executable)

        first_line = File.open(executable, 'rb') { |file| file.gets(4096) }.to_s.strip
        interpreter = first_line.delete_prefix('#!')
        return unless first_line.start_with?('#!/') && File.basename(interpreter).match?(/\Apython[\d.]*\z/) && File.executable?(interpreter)

        interpreter
      end

      def sync_calendars
        result = system('vdirsyncer', 'sync')
        result ? 0 : 1
      end

      def interactive_calendar
        result = system('ikhal', *@args)
        result ? 0 : 1
      end
    end
  end
end
