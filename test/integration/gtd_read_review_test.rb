require 'test_helper'
require 'tmpdir'
require 'fileutils'
require 'open3'
require 'json'

class GtdReadReviewIntegrationTest < Minitest::Test
  def setup
    @tool_path = File.join(project_root, 'tools', 'gtd-read-review')
    @dir = Dir.mktmpdir('gtd-matter-test')
    fake = File.join(@dir, 'matter')
    File.write(fake, "#!#{RbConfig.ruby}\nload #{File.join(project_root, 'test/support/fake_matter.rb').inspect}\n")
    File.chmod(0700, fake)
    @state = File.join(@dir, 'items.json')
    File.write(@state, JSON.generate([{'id' => 'itm_existing', 'title' => 'Existing', 'status' => 'queue'}]))
    @env = {'PATH' => "#{@dir}#{File::PATH_SEPARATOR}#{ENV['PATH']}", 'FAKE_MATTER_STATE' => @state,
            'FAKE_MATTER_CALLS' => "#{@dir}/calls.jsonl", 'GTD_AUDIT_LOG' => "#{@dir}/audit.jsonl"}
  end

  def teardown
    FileUtils.remove_entry(@dir)
  end

  def run_tool(*args)
    Open3.capture3(@env, RbConfig.ruby, @tool_path, *args)
  end

  def success_json(*args)
    output, error, status = run_tool(*args)
    assert status.success?, error
    JSON.parse(output)
  end

  def test_fake_backend_roundtrip_preserves_content_ids_pages_and_mutation_receipts
    saved = success_json('add', 'https://example.com/article', '--json')
    assert_equal 'itm_saved', saved['id']
    page = success_json('list', '--limit', '1')
    assert page['has_more']
    second_page = success_json('list', '--limit', '1', '--cursor', page['next_cursor'])
    assert_equal ['itm_saved'], second_page['results'].map { |item| item['id'] }
    refute second_page['has_more']
    assert_equal 2, success_json('list', '--all')['results'].size
    assert_equal "# Article\nFull body", success_json('read', 'itm_saved')['markdown']
    updated = success_json('update', 'itm_saved', '--favorite', 'true', '--progress', '0.5')
    assert updated['is_favorite']
    assert_equal 0.5, updated['reading_progress']
    archived = success_json('archive', 'itm_saved')
    assert_equal 'archive', archived['status']
    assert_equal 0.5, archived['reading_progress']
    assert_equal ['itm_saved'], success_json('list', '--status', 'archive')['results'].map { |item| item['id'] }
    success_json('update', 'itm_saved', '--status', 'queue')
    assert_equal 'queue', success_json('read', 'itm_saved')['status']
    output, error, status = run_tool('delete', 'itm_saved', '--receipt-json')
    assert status.success?, error
    receipt = JSON.parse(output.lines.last)
    assert_equal 'delete', receipt['action']
    assert_equal 'itm_saved', receipt['resource_id']
    refute run_tool('read', 'itm_saved').last.success?
    assert_equal ['itm_existing'], JSON.parse(File.read(@state)).map { |item| item['id'] }
    receipts = File.readlines(@env['GTD_AUDIT_LOG']).map { |line| JSON.parse(line) }
    assert_equal %w[add update archive update delete], receipts.map { |entry| entry['action'] }
    assert receipts.all? { |entry| entry['resource_id'] == 'itm_saved' }
    refute File.read(@env['GTD_AUDIT_LOG']).include?('Full body')
  end

  def test_add_verifies_and_returns_the_canonical_item_after_a_transient_id
    @env['FAKE_MATTER_TRANSIENT_ID'] = 'itm_provisional'

    output, error, status = run_tool('add', 'https://example.com/article', '--receipt-json')

    assert status.success?, error
    assert_equal 'Saved: itm_saved  Saved fixture', output.lines.first.strip
    receipt = JSON.parse(output.lines.last)
    assert_equal 'itm_saved', receipt['resource_id']
    calls = File.readlines(@env['FAKE_MATTER_CALLS']).map { |line| JSON.parse(line) }
    assert_equal ['items', 'save', '--url', 'https://example.com/article', '--status', 'queue'], calls[0]
    assert_equal ['items', 'get', 'itm_provisional'], calls[1]
    assert_equal ['items', 'list', '--status', 'queue', '--order', 'updated', '--limit', '100'], calls[2]
  end

  def test_large_response_survives_backend_pipe_truncation
    File.write(File.join(@dir, 'matter'), <<~RUBY)
      #!#{RbConfig.ruby}
      require 'json'
      payload = JSON.generate({'results' => [{'id' => 'itm_large', 'title' => 'x' * 100_000}], 'has_more' => false})
      STDOUT.write(STDOUT.stat.pipe? ? payload.byteslice(0, 65_536) : payload)
    RUBY

    result = success_json('list', '--status', 'all', '--all')
    assert_equal 'x' * 100_000, result['results'].first['title']
    refute File.exist?(@env['GTD_AUDIT_LOG'])
  end

  def test_invalid_and_help_invocations_cannot_reach_backend
    [%w[update itm_existing --status inbox], %w[delete itm_existing other], %w[add /tmp/a.pdf]].each do |args|
      output, error, status = run_tool(*args)
      refute status.success?, output
      refute_empty error
    end
    %w[list read add update archive delete].each do |command|
      assert run_tool(command, '--help').last.success?
    end
    refute File.exist?(@env['FAKE_MATTER_CALLS'])
    refute File.exist?(@env['GTD_AUDIT_LOG'])
  end

  def test_backend_failure_does_not_write_receipt_or_change_state
    before = File.read(@state)
    @env['FAKE_MATTER_FAIL'] = '1'
    output, error, status = run_tool('archive', 'itm_existing', '--receipt-json')
    refute status.success?
    assert_empty output
    assert_includes error, 'token expired'
    assert_equal before, File.read(@state)
    refute File.exist?(@env['GTD_AUDIT_LOG'])
  end

  def test_help_displays_usage
    output = `ruby #{@tool_path} help`
    assert $?.success?
    assert_match %r{gtd-read-review - Save read/review material}, output
    assert_match /Commands:/, output
  end

  def test_no_command_displays_help
    output = `ruby #{@tool_path}`
    assert $?.success?
    assert_match %r{gtd-read-review - Save read/review material}, output
  end

  def test_add_without_url_shows_error
    output = `ruby #{@tool_path} add 2>&1`
    refute $?.success?
    assert_match /Usage: gtd-read-review add URL/, output
  end

  def test_unknown_command_shows_error
    output = `ruby #{@tool_path} badcmd 2>&1`
    refute $?.success?
    assert_match /Unknown command: badcmd/, output
    assert_match /Run 'gtd-read-review help' for usage/, output
  end
end
