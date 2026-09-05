require 'test_helper'
require 'tmpdir'
require_relative '../../lib/gtd/mindsweep/cli'

class GtdMindsweepIntegrationTest < Minitest::Test
  def test_displays_content_without_wall_clock_delay
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, 'sweep_triggers.txt'), "Work\nHome\n")
      cli = GTD::Mindsweep::CLI.new([], script_dir: dir)
      output = cli.stub(:sleep, nil) { capture_io { assert_equal 0, cli.run }.first }
      assert_match(/Mind Sweep.*Work.*Home.*Complete/m, output)
    end
  end

  def test_fails_if_triggers_file_missing
    Dir.mktmpdir do |dir|
      assert_raises(GTD::Mindsweep::MissingTriggersFile) { GTD::Mindsweep::CLI.new([], script_dir: dir).run }
    end
  end
end
