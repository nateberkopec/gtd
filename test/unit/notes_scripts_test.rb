require_relative '../test_helper'
require 'open3'

class NotesScriptsTest < Minitest::Test
  %w[create-note append-to-note].each do |name|
    define_method("test_#{name.tr('-', '_')}_preserves_and_escapes_text") do
      skip 'Requires macOS AppleScript' unless RUBY_PLATFORM.include?('darwin')

      path = File.join(project_root, '.agents/skills/process-inbox/scripts', "#{name}.applescript")
      helpers = File.read(path).split('on toHTML', 2).last
      script = <<~APPLESCRIPT
        return toHTML("#somedaymaybe" & linefeed & "A & B < C > D" & linefeed & linefeed & "https://example.com/?a=1&b=2")

        on toHTML#{helpers}
      APPLESCRIPT
      output, error, status = Open3.capture3('osascript', '-', stdin_data: script)

      assert status.success?, error
      assert_equal '<div>#somedaymaybe</div><div>A &amp; B &lt; C &gt; D</div><div><br></div><div>https://example.com/?a=1&amp;b=2</div>', output.strip
    end
  end
end
