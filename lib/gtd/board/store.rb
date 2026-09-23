require_relative 'card'

module GTD
  module Board
    # Everything that is not a card: the event log, the pool snapshot, board-level state, commands.
    class Store
      attr_reader :root

      def initialize(root)
        @root = root.prepare
      end

      def cards = Card.all(root)
      def card(id) = Card.load(root, id)

      def cards_by_state
        cards.group_by(&:state).tap { |groups| Card::STATES.each { |state| groups[state] ||= [] } }
      end

      def source_key_taken?(key)
        cards.any? { |card| card.state != 'done' && card.source_keys.include?(key) }
      end

      # Events are one JSON object per line: {ts, type, card, job, text}.
      def emit(type, text, card: nil, job: nil)
        line = JSON.generate({'ts' => Clock.now, 'type' => type, 'card' => card, 'job' => job, 'text' => text})
        File.open(root.events_file, 'a') { |file| file.puts(line) }
      end

      def events_since(offset)
        return [[], offset] unless File.exist?(root.events_file)
        File.open(root.events_file) do |file|
          file.seek(offset)
          lines = file.read
          [lines.split("\n").reject(&:empty?), offset + lines.bytesize]
        end
      end

      def events_size = File.exist?(root.events_file) ? File.size(root.events_file) : 0

      def pool = JSONFile.read(root.pool_file, {'running' => [], 'queued' => []})
      def write_pool(data) = JSONFile.write(root.pool_file, data)

      STEPS = ['Gather', 'Clarify', 'Dedup audit', 'Priority audit', 'Finish'].freeze
      STEP_STATES = %w[not_started in_progress done].freeze

      def board
        data = JSONFile.read(root.board_file, {})
        {'audits' => [], 'gathered' => [], 'report' => nil, 'started_at' => nil, 'steps' => STEPS.to_h { |step| [step, 'not_started'] }}.merge(data) do |key, default, value|
          key == 'steps' ? default.merge(value || {}) : value
        end
      end
      def update_board
        data = board
        yield data
        JSONFile.write(root.board_file, data)
        data
      end

      def chief_session_dir = File.join(root.job_dir('chief'), 'session')

      def snapshot
        Dir.glob(File.join(root.snapshot_dir, '*.{txt,md}')).sort.map do |file|
          "## #{File.basename(file, '.*')}\n\n#{File.read(file)}"
        end.join("\n\n")
      end

      # Commands are JSON files the web app writes and the daemon consumes in name order.
      def write_command(command, card: nil)
        dir = card ? File.join(root.card_dir(card), 'commands') : root.commands_dir
        FileUtils.mkdir_p(dir)
        JSONFile.write(File.join(dir, "#{Ids.generate}.json"), command.merge('card' => card))
      end

      def consume_commands
        files = Dir.glob(File.join(root.commands_dir, '*.json')) + Dir.glob(File.join(root.cards_dir, '*', 'commands', '*.json'))
        files.sort_by { |file| File.basename(file) }.filter_map do |file|
          command = JSONFile.read(file)
          File.delete(file)
          command
        end
      end

      def wipe
        root.wipe
        write_pool({'running' => [], 'queued' => []})
      end
    end
  end
end
