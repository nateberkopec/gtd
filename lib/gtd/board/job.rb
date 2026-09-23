require 'digest'
require_relative 'pi_process'
require_relative 'agents'

module GTD
  module Board
    # A unit of agent work: one Pi session run for one prompt. Card jobs (propose, act, message)
    # are keyed by card id; board jobs (gatherers, audits, finisher) are keyed by agent name.
    class Job
      PRIORITY = {'act' => 0, 'message' => 0, 'board' => 1, 'propose' => 2, 'chief' => 0}.freeze

      attr_reader :key, :agent, :kind, :card_id, :prompt, :session_dir, :queued_at
      attr_accessor :process, :nudged, :handed_back, :last_tool, :last_tool_at, :phase

      def initialize(key:, agent:, kind:, prompt:, session_dir:, card_id: nil)
        @key = key
        @agent = agent
        @kind = kind
        @prompt = prompt
        @session_dir = session_dir
        @card_id = card_id
        @queued_at = Time.now
        @nudged = false
        @handed_back = false
        @phase = kind
      end

      def priority = PRIORITY.fetch(kind)
      def running? = !process.nil?
      def board_job? = card_id.nil?

      def start(root:, log:)
        FileUtils.mkdir_p(session_dir)
        env = {
          'GTD_BOARD_ROOT' => root.path, 'GTD_BOARD_AGENT' => agent.name, 'GTD_BOARD_JOB' => key,
          'GTD_BOARD_CARD' => card_id.to_s, 'GTD_BOARD_SESSION' => session_dir
        }
        # --no-ding silences the pi-ding extension; nine agents chiming per card is not a feature.
        args = ['--session-id', session_id, '--session-dir', session_dir, '--name', key, '--no-ding', *agent.cli_args]
        self.process = PiProcess.new(args: args, env: env, cwd: Root.repo, log: log)
        process.prompt(prompt)
        self
      end

      def session_id
        # Pi wants a UUID-shaped session id; derive one deterministically from the job key.
        digest = Digest::MD5.hexdigest(key)
        [digest[0, 8], digest[8, 4], digest[12, 4], digest[16, 4], digest[20, 12]].join('-')
      end

      def pool_row(title)
        {
          'job' => key, 'agent' => agent.name, 'card' => card_id, 'title' => title, 'phase' => phase,
          'last_tool' => last_tool, 'last_tool_at' => last_tool_at, 'started_at' => process&.started_at&.utc&.iso8601
        }
      end
    end
  end
end
