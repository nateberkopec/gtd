require 'fileutils'
require 'json'
require 'time'
require 'securerandom'

module GTD
  module Board
    class Error < StandardError; end

    # Filesystem layout under the board root (default tmp/board):
    #   cards/<id>/card.json, attachments/, session/, commands/
    #   jobs/<name>/session/           gatherer, audit, and finisher sessions
    #   commands/*.json                board-level commands from the web app
    #   events.jsonl                   daemon event log, tailed by the web app for SSE
    #   pool.json                      running and queued agents, rewritten each tick
    #   board.json                     board-level state (audits run, last report)
    class Root
      attr_reader :path

      def self.repo
        File.expand_path('../../..', __dir__)
      end

      def self.default
        new(ENV.fetch('GTD_BOARD_ROOT', File.join(repo, 'tmp', 'board')))
      end

      def initialize(path)
        @path = File.expand_path(path)
      end

      def cards_dir = File.join(path, 'cards')
      def jobs_dir = File.join(path, 'jobs')
      def commands_dir = File.join(path, 'commands')
      def snapshot_dir = File.join(path, 'snapshot')
      def previews_dir = File.join(path, 'previews')
      def events_file = File.join(path, 'events.jsonl')
      def pool_file = File.join(path, 'pool.json')
      def board_file = File.join(path, 'board.json')
      def card_dir(id) = File.join(cards_dir, id)
      def job_dir(name) = File.join(jobs_dir, name)

      def prepare
        [path, cards_dir, jobs_dir, commands_dir, snapshot_dir, previews_dir].each { |dir| FileUtils.mkdir_p(dir) }
        FileUtils.touch(events_file)
        self
      end

      def wipe
        FileUtils.rm_rf([cards_dir, jobs_dir, snapshot_dir, previews_dir, board_file])
        File.write(events_file, '')
        prepare
      end
    end

    module Clock
      def self.now = Time.now.utc.iso8601(3)
    end

    module Ids
      def self.generate = "#{Time.now.utc.strftime('%Y%m%dT%H%M%S%L')}-#{SecureRandom.hex(3)}"
    end

    module JSONFile
      def self.read(path, default = nil)
        return default unless File.exist?(path)
        JSON.parse(File.read(path))
      rescue JSON::ParserError
        default
      end

      def self.write(path, data)
        FileUtils.mkdir_p(File.dirname(path))
        tmp = "#{path}.#{SecureRandom.hex(4)}.tmp"
        File.write(tmp, JSON.pretty_generate(data))
        File.rename(tmp, path)
      end
    end
  end
end
