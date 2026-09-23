require 'yaml'
require_relative 'root'

module GTD
  module Board
    # Agent definitions live in .pi/agents/<name>.md: YAML frontmatter plus a markdown body used
    # as the appended system prompt. Frontmatter keys: name, description, model, thinking, tools.
    class Agent
      GATHERERS = %w[gatherer-filesystem gatherer-email gatherer-todoist gatherer-tickler].freeze
      AUDITS = %w[audit-dedup audit-priority].freeze

      attr_reader :name, :description, :model, :thinking, :tools, :prompt

      def self.dir = ENV.fetch('GTD_BOARD_AGENTS_DIR', File.join(Root.repo, '.pi', 'agents'))

      def self.all
        Dir.glob(File.join(dir, '*.md')).sort.map { |file| load(file) }.to_h { |agent| [agent.name, agent] }
      end

      def self.load(file)
        text = File.read(file)
        match = text.match(/\A---\n(.*?)\n---\n(.*)\z/m) or raise Error, "#{file}: missing frontmatter"
        meta = YAML.safe_load(match[1]) || {}
        new(meta.merge('prompt' => match[2].strip, 'name' => meta['name'] || File.basename(file, '.md')))
      end

      def initialize(attrs)
        @name = attrs.fetch('name')
        @description = attrs['description'].to_s
        @model = attrs['model']
        @thinking = attrs['thinking']
        @tools = Array(attrs['tools']).flat_map { |tool| tool.to_s.split(',') }.map(&:strip).reject(&:empty?)
        @prompt = attrs['prompt'].to_s
      end

      def audit? = name.start_with?('audit-')
      def gatherer? = name.start_with?('gatherer-')
      def shepherd? = name == 'shepherd'

      def cli_args
        args = []
        args += ['--model', model] if model
        args += ['--thinking', thinking.to_s] if thinking
        args += ['--tools', tools.join(',')] unless tools.empty?
        args += ['--append-system-prompt', prompt] unless prompt.empty?
        args
      end
    end
  end
end
