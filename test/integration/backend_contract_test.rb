require 'test_helper'; require 'open3'
require_relative '../../lib/gtd/action/help_text'
class BackendContractTest < Minitest::Test
  CONTRACTS = [
    [%w[himalaya envelope list --help], ['[QUERY]']],
    [%w[himalaya message save --help], ['--folder', '--output']],
    [%w[khal new --help], ['--interactive']],
    [%w[khal edit --help], ['Usage:']],
    [%w[remindctl delete --help], ['--force', '--no-input']]
  ].freeze
  def test_action_skill_flags_are_documented_by_wrapper
    help = GTD::Action::HELP_TEXT
    Dir.glob(File.join(project_root, '.agents/skills/*/SKILL.md')).each do |path|
      File.readlines(path).grep(/gtd-action/).flat_map { |line| line.scan(/--[a-z-]+/) }.each do |flag|
        assert_includes help, flag, "#{File.basename(File.dirname(path))} uses undocumented #{flag}"
      end
    end
  end
  def test_pinned_backend_command_contracts
    return unless RUBY_PLATFORM.include?('darwin')
    CONTRACTS.each do |argv, expected|
      next unless system('which', argv.first, out: File::NULL)
      output, status = Open3.capture2e(*argv)
      assert status.success?, "#{argv.join(' ')} failed: #{output}"
      expected.each { |token| assert_includes output, token, "#{argv.join(' ')} missing #{token}" }
    end
  end
end
