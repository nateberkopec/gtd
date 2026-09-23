require_relative 'daemon'
require_relative 'transcript'

module GTD
  module Board
    HELP_TEXT = <<~HELP
      gtd-board - kanban board for inbox processing, driven by Pi agents

      Commands:
        daemon              Run the agent daemon (owns Pi processes; reads command files)
        web                 Run the web app with Puma (config/puma.rb)
        smoke               Run one real gatherer-todoist pass and print the first proposal
        help                Show this help

      Environment:
        GTD_BOARD_ROOT         Board directory (default tmp/board)
        GTD_BOARD_PI           Pi binary (default pi); tests and demo point this at a fake
        GTD_BOARD_PORT         Web port (default 4680)
        GTD_BOARD_CONCURRENCY  Max running agents (default 10)
    HELP

    class CLI
      def initialize(args)
        @args = args
      end

      def run
        case @args.first
        when 'daemon' then Daemon.new(store: Store.new(Root.default)).run
        when 'web' then exec('bundle', 'exec', 'puma', '-C', File.join(Root.repo, 'config', 'puma.rb'), File.join(Root.repo, 'config.ru'))
        when 'smoke' then smoke
        when 'help', '-h', '--help', nil then puts HELP_TEXT
        else raise Error, "Unknown command: #{@args.first}"
        end
        0
      end

      # A real-Pi rehearsal on a throwaway board: the chief starts, a real gatherer-todoist reads the
      # inbox, the chief launches real shepherds, and the first proposal is printed. Nothing is
      # clicked, so nothing in Todoist changes. Costs real model calls.
      def smoke
        store = Store.new(Root.new(File.join(Root.repo, 'tmp', 'board-smoke')))
        store.wipe
        daemon = Daemon.new(store: store, max_concurrency: 3)
        daemon.boot
        daemon.ensure_chief
        store.write_command({'type' => 'launch', 'agent' => 'gatherer-todoist'})
        deadline = Time.now + 900
        until (card = store.cards.find { |c| c.state == 'needs_me' }) || Time.now > deadline
          daemon.tick
        end
        puts card ? JSON.pretty_generate(card.to_h) : 'No proposal within 15 minutes'
        puts "Chief said: #{Transcript.for_session_dir(store.chief_session_dir).select { |r| r[:role] == 'assistant' }.map { |r| r[:text] }.join(' | ')}"
        puts "Board kept at #{store.root.path}; events in events.jsonl, stderr in pi.log."
      ensure
        daemon&.instance_variable_get(:@running)&.each_value { |job| job.process.stop }
        daemon&.instance_variable_get(:@chief)&.process&.stop
      end
    end
  end
end
