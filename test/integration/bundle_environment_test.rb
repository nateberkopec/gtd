require 'test_helper'
require 'open3'

class BundleEnvironmentTest < Minitest::Test
  def test_project_bundle_ignores_inherited_bundle_environment
    helper = File.expand_path('../../bin/with-clean-bundle', __dir__)
    poison = {
      'BUNDLE_GEMFILE' => '/tmp/unrelated/Gemfile',
      'BUNDLE_LOCKFILE' => '/tmp/unrelated/Gemfile.lock',
      'BUNDLE_BIN_PATH' => '/tmp/unrelated/bundle'
    }

    output, status = Open3.capture2e(poison, helper, 'bundle', 'exec', 'puma', '--version')

    assert status.success?, output
    assert_match(/puma version/i, output)
  end
end
