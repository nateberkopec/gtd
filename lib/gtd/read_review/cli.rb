require_relative '../mutation'

module GTD
  module ReadReview
    class Error < StandardError; end
    class MissingURL < Error; end
    class UnknownCommand < Error; end

    class CLI
      MUTATIONS = %w[add a save s].freeze
      HELP_TEXT = <<~HELP
        gtd-read-review - Save read/review material to Matter

        Commands:
          add URL    Save an article or hosted document URL to Matter

        Examples:
          gtd-read-review add https://example.com/article
          gtd-read-review add "https://example.com/document.pdf"

        Matter currently accepts only HTTP(S) URLs, not local files.
      HELP

      def initialize(argv)
        argv = argv.dup
        @receipt_json = !!argv.delete('--receipt-json')
        @command = argv[0]
        @args = argv[1..]
      end

      def run
        result = case @command
        when 'add', 'a', 'save', 's'
          add_url
        when 'help', '-h', '--help', nil
          puts HELP_TEXT
          0
        else
          raise UnknownCommand, @command
        end
        GTD::Mutation.record(tool: 'read-review', action: @command, resource_type: 'item', print: @receipt_json) if result.zero? && MUTATIONS.include?(@command)
        result
      end

      private

      def add_url
        raise MissingURL if @args.empty?

        system('matter', 'items', 'save', '--url', @args[0], '--status', 'queue', '--plain') ? 0 : 1
      end
    end
  end
end
