require 'test_helper'
require 'fileutils'
require 'open3'

class BoardSessionTest < Minitest::Test
  def test_each_launch_allocates_a_new_root_without_removing_the_previous_one
    launcher = File.expand_path('../../bin/board', __dir__)
    first = print_root(launcher)
    FileUtils.mkdir_p(first)
    marker = File.join(first, 'kept')
    File.write(marker, '')

    second = print_root(launcher)

    refute_equal first, second
    assert File.exist?(marker)
    assert_equal File.join(project_root, 'tmp', 'board-sessions'), File.dirname(first)
  ensure
    FileUtils.rm_rf(first) if first&.start_with?(File.join(project_root, 'tmp', 'board-sessions'))
  end

  def test_explicit_root_reopens_an_existing_session
    launcher = File.expand_path('../../bin/board', __dir__)
    root = File.join(project_root, 'tmp', 'existing-board-session')
    output, status = Open3.capture2e({'GTD_BOARD_ROOT' => root}, launcher, '--print-root')

    assert status.success?, output
    assert_equal root, output.strip
  end

  def test_resume_launcher_selects_an_existing_session_by_id
    session_id = "resume-test-#{Process.pid}"
    root = File.join(project_root, 'tmp', 'board-sessions', session_id)
    FileUtils.mkdir_p(File.join(root, 'cards'))
    File.write(File.join(root, 'events.jsonl'), '')

    launcher = File.expand_path('../../bin/board-resume', __dir__)
    output, status = Open3.capture2e(launcher, '--print-root', session_id)

    assert status.success?, output
    assert_equal root, output.strip
  ensure
    FileUtils.rm_rf(root) if root&.start_with?(File.join(project_root, 'tmp', 'board-sessions'))
  end

  private

  def print_root(launcher)
    output, status = Open3.capture2e({'GTD_BOARD_ROOT' => nil}, launcher, '--print-root')
    assert status.success?, output
    output.strip
  end
end
