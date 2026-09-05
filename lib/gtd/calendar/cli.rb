require 'date'
require_relative '../mutation'

module GTD
  module Calendar
    class Error < StandardError; end
    class UnknownCommand < Error; end

    class CLI
      MUTATIONS = %w[add new edit e delete d].freeze
      HELP_TEXT = <<~HELP
        gtd-calendar - Calendar CLI wrapper (khal + vdirsyncer)

        Commands:
          list [DAYS]       List upcoming events (default: 7 days)
          past [DAYS]       List past events (default: 7 days)
          today             List today's events
          tomorrow          List tomorrow's events
          add               Add an event interactively
          new SUMMARY       Quick add event
          edit              Edit events interactively
          delete            Delete an event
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
        when 'edit', 'e'
          edit_event
        when 'delete', 'd'
          delete_event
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
        GTD::Mutation.record(tool: 'calendar', action: @command, resource_type: 'event', print: @receipt_json) if result.zero? && MUTATIONS.include?(@command)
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

      def edit_event
        result = system('khal', 'edit', *@args)
        result ? 0 : 1
      end

      def delete_event
        result = system('khal', 'edit', *@args)
        result ? 0 : 1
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
