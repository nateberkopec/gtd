require 'test_helper'; require 'json'; require 'tmpdir'
require_relative '../../../lib/gtd/mutation'
class GTD::MutationTest < Minitest::Test
  def test_audit_has_allowlisted_redacted_schema_and_private_mode
    Dir.mktmpdir do |dir|
      path = File.join(dir, 'audit.jsonl')
      with_env('GTD_AUDIT_LOG', path) do
        output = capture_io do
          GTD::Mutation.record(tool: 'email', action: 'draft', resource_type: 'message', resource_id: '42', print: true)
        end.first
        receipt = JSON.parse(output); assert_equal %w[action resource_id resource_type status timestamp tool], receipt.keys.sort
        refute_match(/address|subject|token|body|argv/i, File.read(path))
        assert_equal 0o600, File.stat(path).mode & 0o777
      end
    end
  end
end
