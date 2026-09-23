require 'json'

module GTD
  module Board
    # Token and cost totals, summed from the usage Pi records on every assistant message in a
    # session file. Covers every agent: the chief, gatherers, shepherds, audits, and the finisher.
    module Usage
      EMPTY = {'cost' => 0.0, 'input' => 0, 'output' => 0, 'cache_read' => 0, 'total_tokens' => 0, 'messages' => 0}.freeze

      module_function

      def for_session_dir(dir)
        Dir.glob(File.join(dir, '**', '*.jsonl')).map { |file| for_file(file) }.reduce(EMPTY.dup) { |sum, part| add(sum, part) }
      end

      def for_file(path)
        File.foreach(path).reduce(EMPTY.dup) do |sum, line|
          entry = begin
            JSON.parse(line)
          rescue JSON::ParserError
            nil
          end
          usage = entry.dig('message', 'usage') if entry && entry['type'] == 'message' && entry.dig('message', 'role') == 'assistant'
          next sum unless usage.is_a?(Hash)
          add(sum, 'cost' => usage.dig('cost', 'total').to_f, 'input' => usage['input'].to_i, 'output' => usage['output'].to_i,
                   'cache_read' => usage['cacheRead'].to_i, 'total_tokens' => usage['totalTokens'].to_i, 'messages' => 1)
        end
      end

      # Everything under the board root: jobs/*/session and cards/*/session.
      def for_board(root)
        dirs = Dir.glob(File.join(root.jobs_dir, '*', 'session')) + Dir.glob(File.join(root.cards_dir, '*', 'session'))
        dirs.map { |dir| for_session_dir(dir) }.reduce(EMPTY.dup) { |sum, part| add(sum, part) }.merge('sessions' => dirs.size)
      end

      def add(a, b)
        EMPTY.keys.to_h { |key| [key, a[key] + b[key]] }
      end

      def format(usage)
        tokens = usage['total_tokens']
        tokens_text = tokens >= 1_000_000 ? "#{(tokens / 1_000_000.0).round(1)}M" : tokens >= 1000 ? "#{(tokens / 1000.0).round}k" : tokens.to_s
        "$#{Kernel.format('%.2f', usage['cost'])} · #{tokens_text} tokens · #{usage['messages']} model turns"
      end
    end
  end
end
