require 'json'

module GTD
  module Board
    # Renders a Pi session file (JSONL, version 3) as a flat list of rows for the log modal.
    # Rows: {role: user|assistant|tool|result|custom, text:, name:}.
    class Transcript
      MAX_RESULT = 600

      def self.for_session_dir(dir)
        file = Dir.glob(File.join(dir, '**', '*.jsonl')).max_by { |path| File.mtime(path) }
        file ? new(File.read(file)).rows : []
      end

      def initialize(jsonl)
        @jsonl = jsonl
      end

      def rows
        @jsonl.each_line.filter_map do |line|
          entry = JSON.parse(line) rescue next
          next unless entry['type'] == 'message'
          render(entry['message'] || {})
        end.flatten
      end

      private

      def render(message)
        content = message['content']
        content = [{'type' => 'text', 'text' => content}] if content.is_a?(String)
        case message['role']
        when 'user'
          [{role: 'user', text: texts(content)}]
        when 'assistant'
          Array(content).filter_map do |block|
            case block['type']
            when 'text' then block['text'].to_s.strip.empty? ? nil : {role: 'assistant', text: block['text']}
            when 'toolCall' then {role: 'tool', name: block['name'], text: JSON.generate(block['arguments'] || {})[0, 300]}
            end
          end
        when 'toolResult'
          [{role: 'result', text: texts(content)[0, MAX_RESULT]}]
        when 'custom'
          [{role: 'custom', text: texts(content)}]
        end
      end

      def texts(content)
        Array(content).select { |block| block['type'] == 'text' }.map { |block| block['text'].to_s }.join("\n")
      end
    end
  end
end
