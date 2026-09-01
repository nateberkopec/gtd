require 'json'
require 'open3'

module GTD
  module Reminders
    class Error < StandardError; end
    class UnknownCommand < Error; end
  end
end

require_relative 'recurrence'

module GTD
  module Reminders
    class CLI
      HELP_TEXT = <<~HELP
        gtd-reminders - Reminders.app CLI wrapper (remindctl)

        This tool functions as a 'tickler file' - reminders that surface on specific dates.

        Commands:
          list [LIST]           List reminders (default: all lists)
          add TEXT              Create a reminder
            --due DATE            Due date (YYYY-MM-DD for all-day, or a remindctl date string)
            --repeat RULE         Recurrence rule (requires --due)
          edit ID [OPTIONS]     Edit a reminder using a stable ID prefix
            --repeat RULE         Set or replace the recurrence rule
            --clear-repeat        Remove the recurrence rule
          repeat ID             Show a reminder's recurrence rule
          complete ID           Mark reminder complete using a stable ID prefix
          delete ID             Delete a reminder using a stable ID prefix
          lists                 Show available reminder lists
          due                   Show reminders due today
          overdue               Show overdue reminders

        #{Recurrence::USAGE.gsub("\n", "\n        ")}

        Note: Requires Reminders access permission
          System Settings > Privacy & Security > Reminders
      HELP

      DATE_ONLY_PATTERN = /^\d{4}-\d{2}-\d{2}$/
      STABLE_ID_PATTERN = /\A[0-9A-F-]{8,}\z/i
      OUTPUT_FLAGS = ['--json', '--json-output', '--jsonOutput', '-j', '--plain', '--quiet', '-q'].freeze
      REMINDER_TOOL = File.expand_path('../../../tools/_gtd-reminders/reminder-tool.swift', __dir__)

      def initialize(argv)
        @command = argv[0]
        @args = argv[1..]
      end

      def run
        case @command
        when 'list', 'l'
          list_reminders
        when 'add', 'new'
          add_reminder
        when 'edit', 'update'
          edit_reminder
        when 'repeat'
          show_recurrence
        when 'complete', 'c', 'done'
          complete_reminder
        when 'delete', 'd', 'remove'
          delete_reminder
        when 'lists'
          list_lists
        when 'due', 'today'
          show_due_today
        when 'overdue'
          show_overdue
        when 'help', '-h', '--help', nil
          puts HELP_TEXT
          0
        else
          raise UnknownCommand, @command
        end
      end

      private

      def list_reminders
        args = @args.empty? ? @args : with_stable_output(@args)
        system('remindctl', 'list', *args) ? 0 : 1
      end

      def add_reminder
        args, repeat_rule, clear_repeat = extract_repeat(@args)
        raise Error, '--clear-repeat only applies to edit' if clear_repeat

        due_value = extract_due_value(args)
        raise Error, '--repeat requires --due' if repeat_rule && !due_value

        rrule = repeat_rule && Recurrence.to_rrule(repeat_rule)
        date_only = due_value && date_only?(due_value)
        return(system('remindctl', 'add', *args) ? 0 : 1) unless date_only || rrule

        add_with_eventkit_fixups(args, due_value, date_only, rrule)
      end

      # remindctl cannot set all-day due dates or recurrence, so create the reminder,
      # read back its ID, and finish the job through EventKit.
      def add_with_eventkit_fixups(args, due_value, date_only, rrule)
        output_format = detect_output_format(args)
        raw_output, success = if output_format == 'json'
          capture_remindctl('add', *args)
        else
          capture_remindctl('add', '--plain', *strip_output_flags(args))
        end
        return 1 unless success

        reminder_id = output_format == 'json' ? JSON.parse(raw_output)['id'] : raw_output.strip.split("\t")[0]
        return 1 if date_only && !set_date_only_due(reminder_id, due_value)
        return 1 if rrule && !set_recurrence(reminder_id, rrule)

        print_add_result(raw_output, output_format, due_value, rrule)
        0
      end

      def print_add_result(raw_output, output_format, due_value, rrule)
        case output_format
        when 'json', 'plain'
          puts raw_output
        when 'quiet'
          nil
        else
          fields = raw_output.strip.split("\t")
          line = "✓ #{fields[5..].join("\t")} [#{fields[1]}] — #{due_value}"
          line += " (repeats: #{rrule})" if rrule
          puts line
        end
      end

      def edit_reminder
        ensure_stable_id!
        reminder_id = @args.first
        rest, repeat_rule, clear_repeat = extract_repeat(@args[1..])
        raise Error, 'use either --repeat or --clear-repeat, not both' if repeat_rule && clear_repeat

        rrule = repeat_rule && Recurrence.to_rrule(repeat_rule)
        run_remindctl = !rest.empty? || (!rrule && !clear_repeat)
        return 1 if run_remindctl && !system('remindctl', 'edit', reminder_id, *rest)
        return 1 if rrule && !set_recurrence(reminder_id, rrule)
        return 1 if clear_repeat && !clear_recurrence(reminder_id)

        0
      end

      def show_recurrence
        ensure_stable_id!
        reminder_tool('show-recurrence', @args.first) ? 0 : 1
      end

      def complete_reminder
        ensure_stable_id!
        system('remindctl', 'complete', *@args) ? 0 : 1
      end

      def delete_reminder
        ensure_stable_id!
        system('remindctl', 'delete', *@args) ? 0 : 1
      end

      def list_lists
        system('remindctl', 'list') ? 0 : 1
      end

      def show_due_today
        system('remindctl', 'show', 'today', *with_stable_output(@args)) ? 0 : 1
      end

      def show_overdue
        system('remindctl', 'show', 'overdue', *with_stable_output(@args)) ? 0 : 1
      end

      def with_stable_output(args)
        args.any? { |arg| OUTPUT_FLAGS.include?(arg) } ? args : [*args, '--plain']
      end

      def ensure_stable_id!
        id = @args.first
        return if id&.match?(STABLE_ID_PATTERN)

        raise Error, 'A stable reminder ID prefix is required; fetch one with due, overdue, or list LIST'
      end

      def extract_due_value(args)
        args.each_with_index do |arg, i|
          if ['--due', '-d'].include?(arg) && i + 1 < args.length
            return args[i + 1]
          end
        end
        nil
      end

      # Pull --repeat RULE / --repeat=RULE / --clear-repeat out of args (remindctl does not know them).
      # Returns [remaining args, rule or nil, clear flag].
      def extract_repeat(args)
        remaining = []
        rule = nil
        clear = false
        i = 0
        while i < args.length
          arg = args[i]
          if arg == '--repeat'
            rule = args[i + 1].to_s
            i += 2
          elsif arg.start_with?('--repeat=')
            rule = arg.sub('--repeat=', '')
            i += 1
          elsif arg == '--clear-repeat'
            clear = true
            i += 1
          else
            remaining << arg
            i += 1
          end
        end
        [remaining, rule, clear]
      end

      def date_only?(value)
        value.match?(DATE_ONLY_PATTERN)
      end

      def detect_output_format(args)
        return 'json' if args.include?('--json')
        return 'plain' if args.include?('--plain')
        return 'quiet' if args.include?('--quiet')
        'standard'
      end

      def strip_output_flags(args)
        args.reject { |arg| ['--json', '--plain', '--quiet'].include?(arg) }
      end

      def capture_remindctl(*args)
        output, status = Open3.capture2('remindctl', *args)
        [output, status.success?]
      end

      def set_date_only_due(reminder_id, due_value)
        reminder_tool('set-date-only-due', reminder_id, due_value)
      end

      def set_recurrence(reminder_id, rrule)
        reminder_tool('set-recurrence', reminder_id, rrule)
      end

      def clear_recurrence(reminder_id)
        reminder_tool('clear-recurrence', reminder_id)
      end

      def reminder_tool(*args)
        system('/usr/bin/swift', REMINDER_TOOL, *args)
      end
    end
  end
end
