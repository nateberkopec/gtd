require 'test_helper'
require 'open3'

# Runs the real tools/gtd-action executable in a subprocess with test/support/fake_todoist.rb
# preloaded, so every HTTP call is answered with canned data instead of the live API.
class GtdActionIntegrationTest < Minitest::Test
  def setup
    @tool_path = File.join(project_root, 'tools', 'gtd-action')
    @fake_todoist = File.join(project_root, 'test', 'support', 'fake_todoist.rb')
  end

  def run_tool(*args)
    env = { 'TODOIST_API_TOKEN' => 'fake-token' }
    output, status = Open3.capture2e(env, 'ruby', '-r', @fake_todoist, @tool_path, *args)
    [output, status.success?]
  end

  def test_help_displays_usage
    output, success = run_tool('help')
    assert success
    assert_match /gtd-action - Todoist CLI wrapper/, output
    assert_match /Commands:/, output
    assert_match /Priority mapping/, output
  end

  def test_no_command_displays_help
    output, success = run_tool
    assert success
    assert_match /gtd-action - Todoist CLI wrapper/, output
  end

  def test_unknown_command_shows_error
    output, success = run_tool('badcmd')
    refute success
    assert_match /Unknown command: badcmd/, output
    assert_match /Run 'gtd-action help' for usage/, output
  end

  def test_add_without_text_shows_error
    output, success = run_tool('add')
    refute success
    assert_match /--text required/, output
  end

  def test_add_without_project_shows_error
    output, success = run_tool('add', '--text', 'Test task')
    refute success
    assert_match /--project required/, output
    assert_match /Available projects/, output
    assert_match /Personal/, output
    assert_match /Work/, output
  end

  def test_add_without_labels_shows_error
    output, success = run_tool('add', '--text', 'Test task', '--project', 'Work')
    refute success
    assert_match /--labels required/, output
    assert_match /Available labels/, output
    assert_match /computer/, output
    refute_match /--priority/, output
  end

  def test_list_prints_tasks_from_api
    output, success = run_tool('list')
    assert success
    assert_match /t1 \[P3\] Fake task/, output
    assert_includes output, 'Project: 1 "Work"; Parent: none'
    assert_includes output, 'Project: 1 "Work"; Parent: t1 "Fake task"'
  end

  def test_complete_without_id_shows_error
    output, success = run_tool('complete')
    refute success
    assert_match /task ID required/, output
  end

  def test_delete_without_id_shows_error
    output, success = run_tool('delete')
    refute success
    assert_match /--id required/, output
  end

  def test_delete_refuses_active_subtasks
    output, success = run_tool('delete', '--id', 't1')
    refute success
    assert_match /1 active descendants/, output
    assert_match /t2.*Keep this subtask/, output
    assert_match /--expect-descendants/, output
    refute_match /fake_todoist: unexpected DELETE/, output
  end

  def test_modify_without_id_shows_error
    output, success = run_tool('modify', '--text', 'New text')
    refute success
    assert_match /--id required/, output
  end

  def test_modify_without_changes_shows_error
    output, success = run_tool('modify', '--id', '123')
    refute success
    assert_match /no changes specified/, output
  end

  def test_project_add_without_name_shows_error
    output, success = run_tool('project-add')
    refute success
    assert_match /--name required/, output
  end

  def test_project_add_without_parent_shows_error
    output, success = run_tool('project-add', '--name', 'New project')
    refute success
    assert_match /--parent-id required/, output
  end

  def test_section_list_without_project_shows_error
    output, success = run_tool('section-list')
    refute success
    assert_match /--project required/, output
  end

  def test_label_add_without_name_shows_error
    output, success = run_tool('label-add')
    refute success
    assert_match /--name required/, output
  end

  def test_help_flag_variations
    ['-h', '--help'].each do |flag|
      output, success = run_tool(flag)
      assert success, "#{flag} should succeed"
      assert_match /gtd-action - Todoist CLI wrapper/, output
    end
  end

  def test_subcommand_help
    output, success = run_tool('add', '--help')
    assert success
    assert_match /gtd-action add \[TEXT\]/, output
    assert_match /--project, -P NAME/, output
  end

  def test_command_aliases
    %w[l a c m].each do |alias_cmd|
      output, _success = run_tool(alias_cmd)
      refute_match /Unknown command/, output, "Alias '#{alias_cmd}' should be recognized"
    end
  end

  def test_reopen_without_id_shows_error
    output, success = run_tool('reopen')
    refute success
    assert_match /task ID required/, output
  end

  def test_uncomplete_alias_without_id_shows_error
    output, success = run_tool('uncomplete')
    refute success
    assert_match /task ID required/, output
  end

  def test_show_without_id_shows_error
    output, success = run_tool('show')
    refute success
    assert_match /task ID required/, output
  end

  def test_project_show_without_id_shows_error
    output, success = run_tool('project-show')
    refute success
    assert_match /project ID required/, output
  end

  def test_task_comments_without_id_shows_error
    output, success = run_tool('task-comments')
    refute success
    assert_match /--id required/, output
  end

  def test_project_comments_without_id_shows_error
    output, success = run_tool('project-comments')
    refute success
    assert_match /--id required/, output
  end

  def test_task_comment_add_without_id_shows_error
    output, success = run_tool('task-comment-add', '--text', 'Note')
    refute success
    assert_match /--id required/, output
  end

  def test_task_comment_add_without_text_shows_error
    output, success = run_tool('task-comment-add', '--id', '123')
    refute success
    assert_match /--text required/, output
  end

  def test_comment_delete_without_id_shows_error
    output, success = run_tool('comment-delete')
    refute success
    assert_match /--id required/, output
  end

  def test_help_shows_new_commands
    output, success = run_tool('help')
    assert success
    assert_match /reopen/, output
    assert_match /show/, output
    assert_match /project-show/, output
    assert_match /task-comments/, output
    assert_match /completed/, output
    assert_match /activity/, output
    assert_match /overdue/, output
    assert_match /dusty/, output
    assert_match /duplicates/, output
    assert_match /--description/, output
    assert_match /--parent/, output
    assert_match /--limit/, output
  end
end
