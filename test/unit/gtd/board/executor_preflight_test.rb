require 'test_helper'
require 'tmpdir'
require 'stringio'
require_relative '../../../../lib/gtd/board/daemon'

class GTD::Board::ExecutorPreflightTest < Minitest::Test
  AgentStub = Struct.new(:name, :description) do
    def audit? = false
    def gatherer? = name.start_with?('gatherer-')
  end

  class StoreStub
    attr_reader :root, :events

    def initialize(root)
      @root = root
      @events = []
    end

    def emit(*args, **options)
      events << [args, options]
    end
  end

  def test_executor_gatherers_wait_for_one_preflight_while_local_gathering_can_start
    with_daemon do |daemon|
      daemon.launch('gatherer-email', nil)
      daemon.launch('gatherer-todoist', nil)
      daemon.launch('gatherer-filesystem', nil)

      queued = daemon.instance_variable_get(:@queue)
      assert_equal %w[executor-preflight gatherer-email gatherer-todoist gatherer-filesystem], queued.map { |job| job.agent.name }

      assert_equal 'executor-preflight', daemon.send(:dequeue_runnable_job).agent.name
      assert_equal 'gatherer-filesystem', daemon.send(:dequeue_runnable_job).agent.name
      assert_nil daemon.send(:dequeue_runnable_job)

      daemon.instance_variable_set(:@executor_ready, true)
      assert_equal 'gatherer-email', daemon.send(:dequeue_runnable_job).agent.name
      assert_equal 'gatherer-todoist', daemon.send(:dequeue_runnable_job).agent.name
    end
  end

  def test_successful_preflight_connection_releases_executor_gatherers
    with_daemon do |daemon|
      daemon.launch('gatherer-email', nil)
      preflight = daemon.send(:dequeue_runnable_job)

      daemon.send(:handle_event, preflight, {
        'type' => 'tool_execution_end',
        'toolName' => 'mcp',
        'result' => {'details' => {'mode' => 'connect', 'server' => 'server-1'}},
      })

      assert daemon.instance_variable_get(:@executor_ready)
      assert_equal 'gatherer-email', daemon.send(:dequeue_runnable_job).agent.name
    end
  end

  def test_failed_preflight_removes_blocked_gatherers
    with_daemon do |daemon|
      daemon.launch('gatherer-email', nil)
      daemon.launch('gatherer-tickler', nil)
      daemon.send(:dequeue_runnable_job)

      daemon.send(:executor_preflight_failed, 'settled')

      assert_empty daemon.instance_variable_get(:@queue)
      error = daemon.store.events.find { |args, _options| args.first == 'error' }
      assert_includes error.first.last, 'not launching gatherer-email, gatherer-tickler'
    end
  end

  private

  def with_daemon
    Dir.mktmpdir do |dir|
      root = GTD::Board::Root.new(dir)
      names = %w[executor-preflight gatherer-email gatherer-todoist gatherer-tickler gatherer-filesystem]
      agents = names.to_h { |name| [name, AgentStub.new(name, name)] }
      yield GTD::Board::Daemon.new(store: StoreStub.new(root), agents:, logger: StringIO.new)
    end
  end
end
