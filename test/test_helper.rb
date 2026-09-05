require 'minitest/autorun'
require 'minitest/mock'
require 'minitest/reporters'
Minitest::Reporters.use! Minitest::Reporters::SpecReporter.new
ENV['GTD_AUDIT_LOG'] = File.expand_path('tmp/audit.jsonl', __dir__)

module TestHelpers
  def project_root
    File.expand_path('..', __dir__)
  end

  def with_env(key, value)
    original = ENV[key]
    value.nil? ? ENV.delete(key) : ENV[key] = value
    yield
  ensure
    original.nil? ? ENV.delete(key) : ENV[key] = original
  end
end

class Minitest::Test
  include TestHelpers
end
