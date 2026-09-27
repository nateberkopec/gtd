require 'test_helper'
require 'stringio'
require_relative '../../../../lib/gtd/board/daemon'

class GTD::Board::DaemonShutdownTest < Minitest::Test
  class ProcessStub
    attr_reader :stops

    def initialize(error = nil)
      @error = error
      @stops = 0
    end

    def stop
      @stops += 1
      raise @error if @error
    end
  end

  JobStub = Struct.new(:process)

  def test_run_cleanup_stops_workers_and_chief
    worker = ProcessStub.new
    chief = ProcessStub.new
    daemon = daemon_with(worker:, chief:)

    run_without_loop(daemon)

    assert_equal 1, worker.stops
    assert_equal 1, chief.stops
    assert_empty daemon.instance_variable_get(:@running)
    assert_nil daemon.instance_variable_get(:@chief)
  end

  def test_worker_stop_failure_does_not_leave_chief_running
    worker = ProcessStub.new(RuntimeError.new('worker would not stop'))
    chief = ProcessStub.new
    daemon = daemon_with(worker:, chief:)

    run_without_loop(daemon)

    assert_equal 1, worker.stops
    assert_equal 1, chief.stops
    assert_empty daemon.instance_variable_get(:@running)
    assert_nil daemon.instance_variable_get(:@chief)
  end

  private

  def daemon_with(worker:, chief:)
    root = Struct.new(:path).new('/tmp/test-board')
    store = Struct.new(:root).new(root)
    daemon = GTD::Board::Daemon.new(store:, logger: StringIO.new)
    daemon.instance_variable_set(:@running, {'worker' => JobStub.new(worker)})
    daemon.instance_variable_set(:@chief, JobStub.new(chief))
    daemon.instance_variable_set(:@stopping, true)
    daemon
  end

  def run_without_loop(daemon)
    daemon.stub(:boot, nil) do
      daemon.stub(:write_pool, nil) do
        daemon.stub(:trap, nil) { daemon.run }
      end
    end
  end
end
