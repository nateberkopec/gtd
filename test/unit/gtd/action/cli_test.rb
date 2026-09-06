require 'test_helper'
require_relative '../../../../lib/gtd/action/cli'

class GTD::Action::CLITest < Minitest::Test
  def setup
    @api_mock = Minitest::Mock.new
  end

  def test_help_displays_usage_by_default
    cli = GTD::Action::CLI.new([])
    output = capture_io { cli.run }.first
    assert_match /gtd-action - Todoist CLI wrapper/, output
    assert_match /Commands:/, output
  end

  def test_help_command_displays_usage
    cli = GTD::Action::CLI.new(['help'])
    output = capture_io { cli.run }.first
    assert_match /gtd-action - Todoist CLI wrapper/, output
  end

  def test_subcommand_help_displays_command_usage
    cli = GTD::Action::CLI.new(['add', 'Private task text', '--help'])
    output = GTD::Mutation.stub(:record, ->(**) { flunk 'help recorded a mutation' }) { capture_io { cli.run }.first }
    assert_match /Usage:/, output
    assert_match /gtd-action add \[TEXT\]/, output
    assert_match /--project, -P NAME/, output
  end

  def test_subcommand_help_works_for_aliases
    cli = GTD::Action::CLI.new(['a', '--help'])
    output = capture_io { cli.run }.first
    assert_match /gtd-action add \[TEXT\]/, output
  end

  def test_strict_parser_rejects_invalid_arguments_before_api_calls
    [[['add', '--bogus'], /unknown flag --bogus/], [['add', '--text'], /--text requires a value/], [['list', '--project', 'Work'], /not valid for list/], [['show', '1', '2'], /extra positional/], [['complete', '1', '--id', '2'], /either a positional ID or --id/], [['modify', '--id', '1', '--id', '2'], /duplicate flag/], [['--force', 'add', 'x'], /command must come before flags/]].each { |argv, message| assert_match message, assert_raises(ArgumentError) { GTD::Action::CLI.new(argv) }.message }
  end

  def test_unknown_command_raises_error
    cli = GTD::Action::CLI.new(['unknown'])
    error = assert_raises(GTD::Action::UnknownCommand) { cli.run }
    assert_equal 'unknown', error.message
  end

  def test_add_requires_text
    cli = GTD::Action::CLI.new(['add'])
    error = assert_raises(ArgumentError) { cli.run }
    assert_match /--text required/, error.message
  end

  def test_add_requires_project
    api_mock = Minitest::Mock.new
    api_mock.expect :get, [{ 'name' => 'Work' }, { 'name' => 'Personal' }], ['projects']
    api_mock.expect :get, [{ 'name' => 'office' }, { 'name' => 'computer' }], ['labels']

    GTD::Action::ApiClient.stub :new, api_mock do
      cli = GTD::Action::CLI.new(['add', '--text', 'Test task', '--priority', 'normal'])
      error = assert_raises(ArgumentError) { cli.run }
      assert_match /--project required/, error.message
      assert_match /Personal/, error.message
      assert_match /Work/, error.message
    end

    api_mock.verify
  end

  def test_add_requires_labels_unless_forced
    api_mock = Minitest::Mock.new
    api_mock.expect :get, [{ 'name' => 'office' }, { 'name' => 'computer' }], ['labels']

    GTD::Action::ApiClient.stub :new, api_mock do
      cli = GTD::Action::CLI.new(['add', '--text', 'Test task', '--project', 'Work', '--priority', 'normal'])
      error = assert_raises(ArgumentError) { cli.run }
      assert_match /--labels required/, error.message
      assert_match /computer/, error.message
      assert_match /office/, error.message
    end

    api_mock.verify
  end

  def test_add_missing_both_project_and_labels_shows_both_errors
    api_mock = Minitest::Mock.new
    api_mock.expect :get, [{ 'name' => 'Work' }], ['projects']
    api_mock.expect :get, [{ 'name' => 'office' }], ['labels']

    GTD::Action::ApiClient.stub :new, api_mock do
      cli = GTD::Action::CLI.new(['add', '--text', 'Test task'])
      error = assert_raises(ArgumentError) { cli.run }
      assert_match /--project required/, error.message
      assert_match /--labels required/, error.message
    end

    api_mock.verify
  end

  def test_add_with_force_skips_label_check
    api_mock = Minitest::Mock.new
    api_mock.expect :get, [{ 'id' => '456', 'name' => 'Work' }], ['projects']
    api_mock.expect :post, { 'id' => '123' }, ['tasks', Hash]
    api_mock.expect :task_url, 'https://todoist.com/showTask?id=123', ['123']

    GTD::Action::ApiClient.stub :new, api_mock do
      cli = GTD::Action::CLI.new(['add', '--text', 'Test task', '--project', 'Work', '--labels', 'new-context', '--force'])
      output = capture_io { cli.run }.first
      assert_match /123 Test task/, output
    end

    api_mock.verify
  end

  def test_add_enforces_context_project_and_deadline_invariants
    api = Object.new.tap { |object| object.define_singleton_method(:get) { |path| path == 'labels' ? [{ 'name' => 'known' }] : [{ 'id' => '1', 'name' => 'Container' }, { 'id' => '2', 'name' => 'Leaf', 'parent_id' => '1' }] } }
    GTD::Action::ApiClient.stub :new, api do
      assert_match(/unknown labels/, assert_raises(ArgumentError) { GTD::Action::CLI.new(['add', 'x', '--project', 'Leaf', '--labels', 'missing']).run }.message)
      assert_match(/leaf project/, assert_raises(ArgumentError) { GTD::Action::CLI.new(['add', 'x', '--project', 'Container', '--labels', 'known']).run }.message)
      assert_match(/real YYYY-MM-DD/, assert_raises(ArgumentError) { GTD::Action::CLI.new(['add', 'x', '--project', 'Leaf', '--labels', 'known', '--deadline', '2026-99-99']).run }.message)
    end
  end

  def test_add_accepts_positional_text
    api_mock = Minitest::Mock.new
    api_mock.expect :get, [{ 'name' => 'home' }], ['labels']
    api_mock.expect :get, [{ 'id' => '456', 'name' => 'Work' }], ['projects']
    api_mock.expect :post, { 'id' => '123' }, ['tasks', {
      content: 'Unpack bag',
      priority: 2,
      project_id: '456',
      labels: ['home']
    }]
    api_mock.expect :task_url, 'https://todoist.com/showTask?id=123', ['123']

    GTD::Action::ApiClient.stub :new, api_mock do
      cli = GTD::Action::CLI.new([
        'add', 'Unpack bag', '--project', 'Work', '--labels', 'home', '--priority', 'normal'
      ])
      output = capture_io { cli.run }.first
      assert_match /123 Unpack bag/, output
    end

    api_mock.verify
  end

  def test_add_maps_high_priority_to_todoist_p2
    api_mock = Minitest::Mock.new
    api_mock.expect :get, [{ 'name' => 'office' }], ['labels']
    api_mock.expect :get, [{ 'id' => '456', 'name' => 'Work' }], ['projects']
    api_mock.expect :post, { 'id' => '123' }, ['tasks', {
      content: 'Test task',
      priority: 3,
      project_id: '456',
      labels: ['office']
    }]
    api_mock.expect :task_url, 'https://todoist.com/showTask?id=123', ['123']

    GTD::Action::ApiClient.stub :new, api_mock do
      cli = GTD::Action::CLI.new(['add', '--text', 'Test task', '--project', 'Work', '--labels', 'office', '--priority', 'high'])
      capture_io { cli.run }
    end

    api_mock.verify
  end

  def test_add_maps_waiting_priority_to_todoist_p4
    api_mock = Minitest::Mock.new
    api_mock.expect :get, [{ 'name' => 'office' }], ['labels']
    api_mock.expect :get, [{ 'id' => '456', 'name' => 'Work' }], ['projects']
    api_mock.expect :post, { 'id' => '123' }, ['tasks', {
      content: 'Waiting task',
      priority: 1,
      project_id: '456',
      labels: ['office']
    }]
    api_mock.expect :task_url, 'https://todoist.com/showTask?id=123', ['123']

    GTD::Action::ApiClient.stub :new, api_mock do
      cli = GTD::Action::CLI.new(['add', '--text', 'Waiting task', '--project', 'Work', '--labels', 'office', '--priority', 'waiting'])
      capture_io { cli.run }
    end

    api_mock.verify
  end

  def test_add_defaults_priority_to_normal
    api_mock = Minitest::Mock.new
    api_mock.expect :get, [{ 'name' => 'office' }], ['labels']
    api_mock.expect :get, [{ 'id' => '456', 'name' => 'Work' }], ['projects']
    api_mock.expect :post, { 'id' => '123' }, ['tasks', {
      content: 'Test task',
      priority: 2,
      project_id: '456',
      labels: ['office']
    }]
    api_mock.expect :task_url, 'https://todoist.com/showTask?id=123', ['123']

    GTD::Action::ApiClient.stub :new, api_mock do
      cli = GTD::Action::CLI.new(['add', '--text', 'Test task', '--project', 'Work', '--labels', 'office'])
      capture_io { cli.run }
    end

    api_mock.verify
  end

  def test_add_accepts_deadline
    api_mock = Minitest::Mock.new
    api_mock.expect :get, [{ 'name' => 'computer' }], ['labels']
    api_mock.expect :get, [{ 'id' => '456', 'name' => 'Work' }], ['projects']
    api_mock.expect :post, { 'id' => '123' }, ['tasks', {
      content: 'Renew subscription',
      priority: 2,
      deadline_date: '2026-09-25',
      project_id: '456',
      labels: ['computer']
    }]
    api_mock.expect :task_url, 'https://todoist.com/showTask?id=123', ['123']

    GTD::Action::ApiClient.stub :new, api_mock do
      cli = GTD::Action::CLI.new([
        'add', 'Renew subscription', '--project', 'Work', '--labels', 'computer', '--deadline', '2026-09-25'
      ])
      capture_io { cli.run }
    end

    api_mock.verify
  end

  def test_add_unknown_project_suggests_similar_names
    api_mock = Minitest::Mock.new
    api_mock.expect :get, [{ 'name' => 'home' }], ['labels']
    api_mock.expect :get, [
      { 'id' => '1', 'name' => 'Life' },
      { 'id' => '2', 'name' => 'Other Life Actions', 'parent_id' => '1' }
    ], ['projects']
    api_mock.expect :get, [], ['sections']

    GTD::Action::ApiClient.stub :new, api_mock do
      cli = GTD::Action::CLI.new(['add', '--text', 'Test task', '--project', 'Other Life', '--labels', 'home'])
      error = assert_raises(ArgumentError) { cli.run }
      assert_match /project 'Other Life' not found/, error.message
      assert_match /Did you mean: 'Other Life Actions'/, error.message
    end

    api_mock.verify
  end

  def test_add_project_that_is_a_section_points_to_owner
    api_mock = Minitest::Mock.new
    api_mock.expect :get, [{ 'name' => 'computer' }], ['labels']
    api_mock.expect :get, [{ 'id' => '7', 'name' => 'Speedshop Tasks' }], ['projects']
    api_mock.expect :get, [{ 'id' => '99', 'name' => 'Retainer Productivity', 'project_id' => '7' }], ['sections']

    GTD::Action::ApiClient.stub :new, api_mock do
      cli = GTD::Action::CLI.new(['add', '--text', 'Test task', '--project', 'Retainer Productivity', '--labels', 'computer'])
      error = assert_raises(ArgumentError) { cli.run }
      assert_match /is a section of project 'Speedshop Tasks'/, error.message
      assert_match /--project "Speedshop Tasks" --section "Retainer Productivity"/, error.message
    end

    api_mock.verify
  end

  def test_add_rejects_numeric_priority
    cli = GTD::Action::CLI.new(['add', '--text', 'Test task', '--project', 'Work', '--labels', 'office', '--priority', '4'])
    error = assert_raises(ArgumentError) { cli.run }
    assert_match /invalid --priority '4'/, error.message
    assert_match /urgent, high, normal, waiting/, error.message
  end

  def test_modify_maps_urgent_priority_to_todoist_p1
    api_mock = Minitest::Mock.new
    api_mock.expect :post, nil, ['tasks/123', { priority: 4 }]
    api_mock.expect :task_url, 'https://todoist.com/showTask?id=123', ['123']

    GTD::Action::ApiClient.stub :new, api_mock do
      cli = GTD::Action::CLI.new(['modify', '--id', '123', '--priority', 'urgent'])
      capture_io { cli.run }
    end

    api_mock.verify
  end

  def test_complete_requires_id
    cli = GTD::Action::CLI.new(['complete'])
    error = assert_raises(ArgumentError) { cli.run }
    assert_match /task ID required/, error.message
  end

  def test_complete_accepts_positional_id
    api_mock = Minitest::Mock.new
    api_mock.expect :post, nil, ['tasks/12345/close']
    api_mock.expect :task_url, 'https://todoist.com/showTask?id=12345', ['12345']

    GTD::Action::ApiClient.stub :new, api_mock do
      cli = GTD::Action::CLI.new(['complete', '12345'])
      output = capture_io { cli.run }.first
      assert_match /12345/, output
    end

    api_mock.verify
  end

  def test_complete_accepts_flag_id
    api_mock = Minitest::Mock.new
    api_mock.expect :post, nil, ['tasks/12345/close']
    api_mock.expect :task_url, 'https://todoist.com/showTask?id=12345', ['12345']

    GTD::Action::ApiClient.stub :new, api_mock do
      cli = GTD::Action::CLI.new(['complete', '--id', '12345'])
      output = capture_io { cli.run }.first
      assert_match /12345/, output
    end

    api_mock.verify
  end

  def test_delete_requires_id
    cli = GTD::Action::CLI.new(['delete'])
    error = assert_raises(ArgumentError) { cli.run }
    assert_match /--id required/, error.message
  end

  def test_delete_calls_api
    api_mock = Minitest::Mock.new
    api_mock.expect :get, [{ 'id' => 'other-child', 'parent_id' => 'other-parent' }], ['tasks']
    api_mock.expect :delete, nil, ['tasks/999']
    api_mock.expect :task_url, 'https://todoist.com/showTask?id=999', ['999']

    GTD::Action::ApiClient.stub :new, api_mock do
      cli = GTD::Action::CLI.new(['delete', '--id', '999'])
      output = capture_io { cli.run }.first
      assert_match /999/, output
    end

    api_mock.verify
  end

  def test_modify_requires_id
    cli = GTD::Action::CLI.new(['modify', '--text', 'New text'])
    error = assert_raises(ArgumentError) { cli.run }
    assert_match /--id required/, error.message
  end

  def test_modify_requires_changes
    cli = GTD::Action::CLI.new(['modify', '--id', '123'])
    error = assert_raises(ArgumentError) { cli.run }
    assert_match /no changes specified/, error.message
  end

  def test_project_add_requires_name
    cli = GTD::Action::CLI.new(['project-add'])
    error = assert_raises(ArgumentError) { cli.run }
    assert_match /--name required/, error.message
  end

  def test_project_add_requires_parent_id
    cli = GTD::Action::CLI.new(['project-add', '--name', 'New project'])
    error = assert_raises(ArgumentError) { cli.run }
    assert_match /--parent-id required/, error.message
  end

  def test_project_add_refuses_direct_child_of_speedshop
    api_mock = Minitest::Mock.new
    api_mock.expect :get, { 'id' => '123', 'name' => 'Speedshop', 'parent_id' => nil }, ['projects/123']

    GTD::Action::ApiClient.stub :new, api_mock do
      cli = GTD::Action::CLI.new([
        'project-add', '--name', 'New project', '--parent-id', '123'
      ])
      error = assert_raises(GTD::Action::Error) { cli.run }
      assert_match /cannot be added directly under Speedshop/, error.message
    end

    api_mock.verify
  end

  def test_project_add_allows_nested_parent_named_speedshop
    api_mock = Minitest::Mock.new
    api_mock.expect :get,
      { 'id' => '456', 'name' => 'Speedshop', 'parent_id' => '123' },
      ['projects/456']
    api_mock.expect :post,
      { 'id' => '789' },
      ['projects', { name: 'Launch campaign', parent_id: '456' }]
    api_mock.expect :project_url, 'https://todoist.com/showProject?id=789', ['789']

    GTD::Action::ApiClient.stub :new, api_mock do
      cli = GTD::Action::CLI.new([
        'project-add', '--name', 'Launch campaign', '--parent-id', '456'
      ])
      output = capture_io { cli.run }.first
      assert_match %r{https://todoist.com/showProject\?id=789}, output
    end

    api_mock.verify
  end

  def test_project_delete_requires_expected_name
    cli = GTD::Action::CLI.new(['project-delete', '--id', '456'])
    error = assert_raises(ArgumentError) { cli.run }
    assert_match /--expect-name required/, error.message
  end

  def test_project_delete_refuses_name_mismatch
    api_mock = Minitest::Mock.new
    api_mock.expect :get, { 'id' => '456', 'name' => 'Speedshop' }, ['projects/456']

    GTD::Action::ApiClient.stub :new, api_mock do
      cli = GTD::Action::CLI.new([
        'project-delete', '--id', '456', '--expect-name', 'Project Spikes'
      ])
      error = assert_raises(GTD::Action::Error) { cli.run }
      assert_match /expected "Project Spikes", got "Speedshop"/, error.message
    end

    api_mock.verify
  end

  def test_project_delete_verifies_name_before_deleting
    api_mock = Minitest::Mock.new
    api_mock.expect :get, { 'id' => '456', 'name' => 'Project Spikes' }, ['projects/456']
    api_mock.expect :delete, nil, ['projects/456']

    GTD::Action::ApiClient.stub :new, api_mock do
      cli = GTD::Action::CLI.new([
        'project-delete', '--id', '456', '--expect-name', 'Project Spikes'
      ])
      output = capture_io { cli.run }.first
      assert_match /Deleted project: Project Spikes \(456\)/, output
    end

    api_mock.verify
  end

  def test_section_list_requires_project
    cli = GTD::Action::CLI.new(['section-list'])
    error = assert_raises(ArgumentError) { cli.run }
    assert_match /--project required/, error.message
  end

  def test_label_add_requires_name
    cli = GTD::Action::CLI.new(['label-add'])
    error = assert_raises(ArgumentError) { cli.run }
    assert_match /--name required/, error.message
  end

  def test_parse_flags_correctly
    cli = GTD::Action::CLI.new([
      'add',
      '--text', 'Test task',
      '--priority', 'normal',
      '--date', 'tomorrow',
      '--project', 'Work',
      '--section', 'Active',
      '--labels', 'office,computer',
      '--force'
    ])

    assert_equal 'add', cli.instance_variable_get(:@command)
    options = cli.instance_variable_get(:@options)
    assert_equal 'Test task', options[:text]
    assert_equal 'normal', options[:priority]
    assert_equal 'tomorrow', options[:date]
    assert_equal 'Work', options[:project]
    assert_equal 'Active', options[:section]
    assert_equal 'office,computer', options[:labels]
    assert_equal true, options[:force]
  end

  def test_short_flags_work
    cli = GTD::Action::CLI.new([
      'add',
      '-t', 'Test',
      '-p', 'high',
      '-d', 'today',
      '-P', 'Project',
      '-S', 'Section',
      '-l', 'label'
    ])

    options = cli.instance_variable_get(:@options)
    assert_equal 'Test', options[:text]
    assert_equal 'high', options[:priority]
    assert_equal 'today', options[:date]
    assert_equal 'Project', options[:project]
    assert_equal 'Section', options[:section]
    assert_equal 'label', options[:labels]
  end

  def test_parse_description_flag
    cli = GTD::Action::CLI.new(['add', '--description', 'Some notes'])
    options = cli.instance_variable_get(:@options)
    assert_equal 'Some notes', options[:description]
  end

  def test_parse_description_short_flag
    cli = GTD::Action::CLI.new(['add', '-D', 'Some notes'])
    options = cli.instance_variable_get(:@options)
    assert_equal 'Some notes', options[:description]
  end

  def test_parse_parent_flag
    cli = GTD::Action::CLI.new(['add', '--parent', '999'])
    options = cli.instance_variable_get(:@options)
    assert_equal '999', options[:parent_id]
  end

  def test_parse_parent_short_flag
    cli = GTD::Action::CLI.new(['add', '-R', '999'])
    options = cli.instance_variable_get(:@options)
    assert_equal '999', options[:parent_id]
  end

  def test_parse_limit_flag
    cli = GTD::Action::CLI.new(['completed', '--limit', '10'])
    options = cli.instance_variable_get(:@options)
    assert_equal 10, options[:limit]
  end

  def test_parse_limit_short_flag
    cli = GTD::Action::CLI.new(['completed', '-L', '5'])
    options = cli.instance_variable_get(:@options)
    assert_equal 5, options[:limit]
  end

  def test_reopen_requires_id
    cli = GTD::Action::CLI.new(['reopen'])
    error = assert_raises(ArgumentError) { cli.run }
    assert_match /task ID required/, error.message
  end

  def test_reopen_accepts_positional_id
    api_mock = Minitest::Mock.new
    api_mock.expect :post, nil, ['tasks/123/reopen']
    api_mock.expect :task_url, 'https://todoist.com/showTask?id=123', ['123']

    GTD::Action::ApiClient.stub :new, api_mock do
      cli = GTD::Action::CLI.new(['reopen', '123'])
      output = capture_io { cli.run }.first
      assert_match /123/, output
    end

    api_mock.verify
  end

  def test_uncomplete_alias_works
    cli = GTD::Action::CLI.new(['uncomplete'])
    error = assert_raises(ArgumentError) { cli.run }
    assert_match /task ID required/, error.message
  end

  def test_show_requires_id
    cli = GTD::Action::CLI.new(['show'])
    error = assert_raises(ArgumentError) { cli.run }
    assert_match /task ID required/, error.message
  end

  def test_show_displays_task_detail
    task_data = {
      'id' => '123',
      'content' => 'Buy milk',
      'description' => 'Whole milk from store',
      'project_id' => '456',
      'priority' => 2,
      'labels' => ['errands'],
      'deadline' => { 'date' => '2026-09-25' },
      'url' => 'https://todoist.com/showTask?id=123'
    }

    api_mock = Minitest::Mock.new
    api_mock.expect :get, task_data, ['tasks/123']

    GTD::Action::ApiClient.stub :new, api_mock do
      cli = GTD::Action::CLI.new(['show', '123'])
      output = capture_io { cli.run }.first
      assert_match /ID:.*123/, output
      assert_match /Content:.*Buy milk/, output
      assert_match /Description:.*Whole milk/, output
      assert_match /Priority:.*P3/, output
      assert_match /Deadline:.*2026-09-25/, output
      assert_match /Labels:.*errands/, output
    end

    api_mock.verify
  end

  def test_project_show_requires_id
    cli = GTD::Action::CLI.new(['project-show'])
    error = assert_raises(ArgumentError) { cli.run }
    assert_match /project ID required/, error.message
  end

  def test_project_show_displays_detail
    project_data = {
      'id' => '456',
      'name' => 'Work',
      'color' => 'blue',
      'url' => 'https://todoist.com/showProject?id=456'
    }

    api_mock = Minitest::Mock.new
    api_mock.expect :get, project_data, ['projects/456']

    GTD::Action::ApiClient.stub :new, api_mock do
      cli = GTD::Action::CLI.new(['project-show', '456'])
      output = capture_io { cli.run }.first
      assert_match /ID:.*456/, output
      assert_match /Name:.*Work/, output
    end

    api_mock.verify
  end

  def test_task_comments_requires_id
    cli = GTD::Action::CLI.new(['task-comments'])
    error = assert_raises(ArgumentError) { cli.run }
    assert_match /--id required/, error.message
  end

  def test_project_comments_requires_id
    cli = GTD::Action::CLI.new(['project-comments'])
    error = assert_raises(ArgumentError) { cli.run }
    assert_match /--id required/, error.message
  end

  def test_mutation_receipts_use_created_comment_and_moved_task_ids
    receipts = []; api = Object.new.tap { |object| object.define_singleton_method(:post) { |*| { 'id' => 'comment-9' } } }
    GTD::Action::ApiClient.stub(:new, api) { GTD::Mutation.stub(:record, ->(**args) { receipts << args }) do
      capture_io { GTD::Action::CLI.new(['task-comment-add', '--id', 'task-1', '--text', 'Note']).run }
      cli = GTD::Action::CLI.new(['section-move', '--id', 'task-7', '--project', 'Work', '--section', 'Next'])
      cli.stub(:dispatch, 0) { cli.run }
    end }
    assert_equal [['comment', 'comment-9'], ['task', 'task-7']], receipts.map { |receipt| receipt.values_at(:resource_type, :resource_id) }
  end

  def test_task_comment_add_requires_id
    cli = GTD::Action::CLI.new(['task-comment-add', '--text', 'Note'])
    error = assert_raises(ArgumentError) { cli.run }
    assert_match /--id required/, error.message
  end

  def test_task_comment_add_requires_text
    cli = GTD::Action::CLI.new(['task-comment-add', '--id', '123'])
    error = assert_raises(ArgumentError) { cli.run }
    assert_match /--text required/, error.message
  end

  def test_project_comment_add_requires_id
    cli = GTD::Action::CLI.new(['project-comment-add', '--text', 'Note'])
    error = assert_raises(ArgumentError) { cli.run }
    assert_match /--id required/, error.message
  end

  def test_project_comment_add_requires_text
    cli = GTD::Action::CLI.new(['project-comment-add', '--id', '123'])
    error = assert_raises(ArgumentError) { cli.run }
    assert_match /--text required/, error.message
  end

  def test_comment_delete_requires_id
    cli = GTD::Action::CLI.new(['comment-delete'])
    error = assert_raises(ArgumentError) { cli.run }
    assert_match /--id required/, error.message
  end

  def test_task_comments_lists_comments
    comments = [
      { 'id' => 'c1', 'posted_at' => '2025-01-01T00:00:00Z', 'content' => 'First note' },
      { 'id' => 'c2', 'posted_at' => '2025-01-02T00:00:00Z', 'content' => 'Second note' }
    ]

    api_mock = Minitest::Mock.new
    api_mock.expect :get, comments, ['comments?task_id=123']

    GTD::Action::ApiClient.stub :new, api_mock do
      cli = GTD::Action::CLI.new(['task-comments', '--id', '123'])
      output = capture_io { cli.run }.first
      assert_match /c1.*First note/, output
      assert_match /c2.*Second note/, output
    end

    api_mock.verify
  end

  def test_task_comments_prints_and_extracts_html_attachment
    comments = [{
      'id' => 'c1',
      'posted_at' => '2025-01-01T00:00:00Z',
      'content' => '',
      'file_attachment' => {
        'file_name' => 'memo.html',
        'file_type' => 'text/html',
        'file_url' => 'https://example.com/memo.html'
      }
    }]
    api_mock = Minitest::Mock.new
    api_mock.expect :get, comments, ['comments?task_id=123']
    api_mock.expect :download, '<html><p>First &amp; second<br>line</p></html>', ['https://example.com/memo.html']

    GTD::Action::ApiClient.stub :new, api_mock do
      cli = GTD::Action::CLI.new(['task-comments', '--id', '123'])
      output = capture_io { cli.run }.first
      assert_match %r{Attachment URL: https://example.com/memo.html}, output
      assert_match "Transcription: First & second\nline", output
    end

    api_mock.verify
  end

  def test_comment_delete_outputs_id
    api_mock = Minitest::Mock.new
    api_mock.expect :delete, nil, ['comments/c1']

    GTD::Action::ApiClient.stub :new, api_mock do
      cli = GTD::Action::CLI.new(['comment-delete', '--id', 'c1'])
      output = capture_io { cli.run }.first
      assert_match /Deleted comment: c1/, output
    end

    api_mock.verify
  end

  def test_completed_lists_items
    items = [
      { 'task_id' => '1', 'completed_at' => '2025-01-01T00:00:00Z', 'content' => 'Done task' }
    ]

    api_mock = Minitest::Mock.new
    api_mock.expect :get_with_params, items, ['tasks/completed/by_completion_date', Hash]

    GTD::Action::ApiClient.stub :new, api_mock do
      cli = GTD::Action::CLI.new(['completed'])
      output = capture_io { cli.run }.first
      assert_match /1.*Done task/, output
    end

    api_mock.verify
  end

  def test_activity_lists_events
    events = [
      { 'event_date' => '2025-01-01', 'event_type' => 'added', 'object_type' => 'item', 'extra_data' => { 'content' => 'New task' }, 'object_id' => '1' }
    ]

    api_mock = Minitest::Mock.new
    api_mock.expect :get_with_params, events, ['activities', {}]

    GTD::Action::ApiClient.stub :new, api_mock do
      cli = GTD::Action::CLI.new(['activity'])
      output = capture_io { cli.run }.first
      assert_match /added:item.*New task/, output
    end

    api_mock.verify
  end

  def test_help_shows_new_commands
    cli = GTD::Action::CLI.new(['help'])
    output = capture_io { cli.run }.first
    assert_match /reopen/, output
    assert_match /show/, output
    assert_match /project-show/, output
    assert_match /task-comments/, output
    assert_match /project-comments/, output
    assert_match /task-comment-add/, output
    assert_match /comment-delete/, output
    assert_match /completed/, output
    assert_match /activity/, output
    assert_match /--description/, output
    assert_match /--parent/, output
    assert_match /--limit/, output
  end

  def test_modify_accepts_description
    api_mock = Minitest::Mock.new
    api_mock.expect :post, nil, ['tasks/123', { description: 'Updated notes' }]
    api_mock.expect :task_url, 'https://todoist.com/showTask?id=123', ['123']

    GTD::Action::ApiClient.stub :new, api_mock do
      cli = GTD::Action::CLI.new(['modify', '--id', '123', '--description', 'Updated notes'])
      capture_io { cli.run }
    end

    api_mock.verify
  end

  def test_modify_sets_deadline
    api_mock = Minitest::Mock.new
    api_mock.expect :post, nil, ['tasks/123', { deadline_date: '2026-09-25' }]
    api_mock.expect :task_url, 'https://todoist.com/showTask?id=123', ['123']

    GTD::Action::ApiClient.stub :new, api_mock do
      cli = GTD::Action::CLI.new(['modify', '--id', '123', '--deadline', '2026-09-25'])
      capture_io { cli.run }
    end

    api_mock.verify
  end

  def test_modify_clears_deadline
    api_mock = Minitest::Mock.new
    api_mock.expect :post, nil, ['tasks/123', { deadline_date: nil }]
    api_mock.expect :task_url, 'https://todoist.com/showTask?id=123', ['123']

    GTD::Action::ApiClient.stub :new, api_mock do
      cli = GTD::Action::CLI.new(['modify', '--id', '123', '--clear-deadline'])
      capture_io { cli.run }
    end

    api_mock.verify
  end

  def test_modify_maps_normal_priority_to_todoist_p3
    api_mock = Minitest::Mock.new
    api_mock.expect :post, nil, ['tasks/123', { priority: 2 }]
    api_mock.expect :task_url, 'https://todoist.com/showTask?id=123', ['123']

    GTD::Action::ApiClient.stub :new, api_mock do
      cli = GTD::Action::CLI.new(['modify', '--id', '123', '--priority', 'normal'])
      capture_io { cli.run }
    end

    api_mock.verify
  end

  def test_modify_rejects_invalid_priority
    cli = GTD::Action::CLI.new(['modify', '--id', '123', '--priority', '2'])
    error = assert_raises(ArgumentError) { cli.run }
    assert_match /invalid --priority '2'/, error.message
  end

  def test_list_tasks_calls_api
    tasks = [
      { 'id' => '1', 'content' => 'Task one', 'priority' => 2, 'labels' => [] },
      {
        'id' => '2',
        'content' => 'Task two',
        'priority' => 4,
        'labels' => ['errands'],
        'due' => { 'string' => 'tomorrow' },
        'deadline' => { 'date' => '2026-09-25' }
      }
    ]

    api_mock = Minitest::Mock.new
    api_mock.expect :get, tasks, ['tasks']

    GTD::Action::ApiClient.stub :new, api_mock do
      cli = GTD::Action::CLI.new(['list'])
      output = capture_io { cli.run }.first
      assert_match /1 \[P3\] Task one/, output
      assert_match /2 \[P1\] Task two.*\(due: tomorrow\).*\(deadline: 2026-09-25\).*errands/, output
    end

    api_mock.verify
  end

  def test_list_tasks_with_filter
    api_mock = Minitest::Mock.new
    api_mock.expect :get_with_params, [], ['tasks/filter', { query: '##Inbox' }]

    GTD::Action::ApiClient.stub :new, api_mock do
      cli = GTD::Action::CLI.new(['list', '--filter', '##Inbox'])
      capture_io { cli.run }
    end

    api_mock.verify
  end

  def test_list_inbox_calls_api
    tasks = [
      { 'id' => '10', 'content' => 'Inbox item', 'priority' => 1, 'labels' => [] }
    ]

    api_mock = Minitest::Mock.new
    api_mock.expect :get, [{ 'id' => 'inbox_123', 'name' => 'Inbox' }], ['projects']
    api_mock.expect :get_with_params, tasks, ['tasks', { project_id: 'inbox_123' }]
    api_mock.expect :get, [], ['comments?task_id=10']

    GTD::Action::ApiClient.stub :new, api_mock do
      cli = GTD::Action::CLI.new(['inbox'])
      output = capture_io { cli.run }.first
      assert_match /10 \[P4\] Inbox item/, output
    end

    api_mock.verify
  end

  def test_list_inbox_includes_description_and_comments
    tasks = [
      { 'id' => '10', 'content' => 'Inbox item', 'priority' => 1, 'labels' => [], 'description' => "Line one\nLine two" },
      { 'id' => '11', 'content' => 'Second item', 'priority' => 1, 'labels' => [] }
    ]
    comments = [{ 'id' => 'c1', 'posted_at' => '2025-01-01T00:00:00Z', 'content' => 'See link https://example.com' }]

    api_mock = Minitest::Mock.new
    api_mock.expect :get, [{ 'id' => 'inbox_123', 'name' => 'Inbox' }], ['projects']
    api_mock.expect :get_with_params, tasks, ['tasks', { project_id: 'inbox_123' }]
    api_mock.expect :get, comments, ['comments?task_id=10']
    api_mock.expect :get, [], ['comments?task_id=11']

    GTD::Action::ApiClient.stub :new, api_mock do
      cli = GTD::Action::CLI.new(['inbox'])
      output = capture_io { cli.run }.first
      assert_match "10 [P4] Inbox item\n  Project: (unavailable); Parent: none\n  Description: Line one\n  Line two\n  c1 [2025-01-01T00:00:00Z] See link https://example.com\n\n11 [P4] Second item\n", output
    end

    api_mock.verify
  end

  def test_overdue_uses_todoist_filter
    api_mock = Minitest::Mock.new
    api_mock.expect :get_with_params, [{ 'id' => '30', 'content' => 'Late', 'priority' => 2, 'labels' => [] }], ['tasks/filter', { query: 'overdue' }]

    GTD::Action::ApiClient.stub :new, api_mock do
      output = capture_io { GTD::Action::CLI.new(['overdue']).run }.first
      assert_match /30 \[P3\] Late/, output
    end

    api_mock.verify
  end

  def test_dusty_uses_ninety_day_filter
    api_mock = Minitest::Mock.new
    api_mock.expect :get_with_params, [], ['tasks/filter', { query: 'created before: -90 days & no date & no deadline' }]

    GTD::Action::ApiClient.stub :new, api_mock do
      assert_equal 0, GTD::Action::CLI.new(['dusty']).run
    end

    api_mock.verify
  end

  def test_duplicates_groups_normalized_content
    tasks = [
      { 'id' => '1', 'content' => 'Call the dentist', 'priority' => 2, 'labels' => [] },
      { 'id' => '2', 'content' => 'Unique task', 'priority' => 2, 'labels' => [] },
      { 'id' => '3', 'content' => 'call the Dentist!', 'priority' => 2, 'labels' => [] }
    ]
    api_mock = Minitest::Mock.new
    api_mock.expect :get, tasks, ['tasks']

    GTD::Action::ApiClient.stub :new, api_mock do
      output = capture_io { GTD::Action::CLI.new(['duplicates']).run }.first
      assert_match /1 \[P3\] Call the dentist/, output
      assert_match /3 \[P3\] call the Dentist!/, output
      refute_match /Unique task/, output
    end

    api_mock.verify
  end

  def test_duplicates_reports_none
    api_mock = Minitest::Mock.new
    api_mock.expect :get, [{ 'id' => '1', 'content' => 'Only', 'priority' => 2, 'labels' => [] }], ['tasks']

    GTD::Action::ApiClient.stub :new, api_mock do
      output = capture_io { GTD::Action::CLI.new(['duplicates']).run }.first
      assert_match /No duplicate tasks found/, output
    end

    api_mock.verify
  end

  def test_list_waiting_calls_api
    tasks = [
      { 'id' => '20', 'content' => 'Waiting item', 'priority' => 1, 'labels' => [] }
    ]

    api_mock = Minitest::Mock.new
    api_mock.expect :get_with_params, tasks, ['tasks/filter', { query: 'p4' }]

    GTD::Action::ApiClient.stub :new, api_mock do
      cli = GTD::Action::CLI.new(['waiting'])
      output = capture_io { cli.run }.first
      assert_match /20 \[P4\] Waiting item/, output
    end

    api_mock.verify
  end

  def test_list_labels_calls_api
    labels = [
      { 'id' => 'L1', 'name' => 'office' },
      { 'id' => 'L2', 'name' => 'computer' }
    ]

    api_mock = Minitest::Mock.new
    api_mock.expect :get, labels, ['labels']

    GTD::Action::ApiClient.stub :new, api_mock do
      cli = GTD::Action::CLI.new(['labels'])
      output = capture_io { cli.run }.first
      assert_match /L1 office/, output
      assert_match /L2 computer/, output
    end

    api_mock.verify
  end
end
