require 'test_helper'
require 'tmpdir'
require_relative '../../../../lib/gtd/board/job'

class GTD::Board::JobTest < Minitest::Test
  AgentStub = Struct.new(:name, :cli_args)
  ProcessStub = Struct.new(:prompted) do
    def prompt(text) = self.prompted = text
  end

  def test_rpc_arguments_use_only_core_pi_flags
    captured = nil
    process = ProcessStub.new
    factory = lambda do |**options|
      captured = options
      process
    end

    Dir.mktmpdir do |dir|
      root = GTD::Board::Root.new(dir)
      agent = AgentStub.new('chief', ['--model', 'openai/gpt-5.6'])
      job = GTD::Board::Job.new(key: 'chief', agent:, kind: 'chief', prompt: 'Ready', session_dir: File.join(dir, 'session'))
      GTD::Board::PiProcess.stub(:new, factory) { job.start(root:, log: File.join(dir, 'pi.log')) }
    end

    assert_includes captured[:args], '--session-dir'
    refute_includes captured[:args], '--no-ding'
    assert_equal 'Ready', process.prompted
  end
end
