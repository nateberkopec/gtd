require 'test_helper'; require 'open3'
class BackendContractTest < Minitest::Test
  CONTRACTS = [
    [%w[himalaya envelope list --help], ['[QUERY]']],
    [%w[himalaya message save --help], ['--folder', '--output']],
    [%w[khal new --help], ['--interactive']],
    [%w[khal edit --help], ['Usage:']],
    [%w[remindctl delete --help], ['--force', '--no-input']]
  ].freeze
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
