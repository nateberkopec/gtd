require 'open3'
require_relative 'root'

module GTD
  module Board
    # One `pi --mode rpc` subprocess. Commands go in as JSON lines on stdin; events come back as
    # JSON lines on stdout, read by a background thread into a queue the daemon drains each tick.
    class PiProcess
      attr_reader :pid, :started_at, :exit_status

      def self.binary = ENV.fetch('GTD_BOARD_PI', 'pi')

      def initialize(args:, env:, cwd:, log:)
        @queue = Queue.new
        @started_at = Time.now
        @exit_status = nil
        FileUtils.mkdir_p(File.dirname(log))
        @stdin, stdout, @wait = Open3.popen2(env, self.class.binary, '--mode', 'rpc', *args, chdir: cwd, err: [log, 'a'])
        @stdin.sync = true
        @pid = @wait.pid
        @reader = Thread.new { pump(stdout) }
      end

      def write(command)
        @stdin.puts(JSON.generate(command).scrub)
      rescue IOError, Errno::EPIPE
        nil
      end

      def prompt(text) = write({'type' => 'prompt', 'message' => text})
      def steer(text) = write({'type' => 'steer', 'message' => text})
      def abort = write({'type' => 'abort'})

      def events
        list = []
        list << @queue.pop until @queue.empty?
        list
      end

      def alive?
        @wait.alive?
      end

      def stop(grace: 2)
        return unless alive?
        abort
        Process.kill('TERM', pid)
        deadline = Time.now + grace
        sleep 0.05 while alive? && Time.now < deadline
        Process.kill('KILL', pid) if alive?
      rescue Errno::ESRCH
        nil
      ensure
        @stdin.close unless @stdin.closed?
        @exit_status = @wait.value.exitstatus unless alive?
      end

      private

      def pump(stdout)
        stdout.each_line do |line|
          line = line.chomp.delete_suffix("\r")
          next if line.empty?
          begin
            @queue << JSON.parse(line)
          rescue JSON::ParserError
            @queue << {'type' => 'raw', 'text' => line}
          end
        end
      rescue IOError
        nil
      ensure
        @queue << {'type' => 'process_exit'}
      end
    end
  end
end
