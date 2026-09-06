require 'test_helper'
require_relative '../../../../lib/gtd/action/cli'

class GTD::Action::TaskSummariesTest < Minitest::Test
  class InventoryAPI
    attr_reader :calls

    def initialize(tasks:, projects:, selected: tasks, comments: {})
      @tasks, @projects, @selected, @comments = tasks, projects, selected, comments
      @calls = []
    end

    def get(path)
      @calls << path
      case path
      when 'tasks' then @tasks
      when 'projects' then @projects
      else @comments.fetch(path) { raise "Unexpected lookup: #{path}" }
      end
    end

    def get_with_params(path, params)
      @calls << [path, params]
      raise "Unexpected collection: #{path}" unless %w[tasks tasks/filter].include?(path)

      @selected
    end
  end

  def task(id, text, project: 'p1', parent: nil)
    { 'id' => id, 'content' => text, 'project_id' => project, 'parent_id' => parent,
      'priority' => 2, 'labels' => ['computer'] }
  end

  def projects
    [{ 'id' => 'p1', 'name' => 'Trip' }, { 'id' => 'p2', 'name' => 'Trip' },
     { 'id' => 'inbox', 'name' => 'Inbox' }]
  end

  def run_summary(argv, api)
    GTD::Action::ApiClient.stub :new, api do
      GTD::Mutation.stub :record, ->(**) { flunk 'Summary mutated data' } do
        capture_io { assert_equal 0, GTD::Action::CLI.new(argv).run }.first
      end
    end
  end

  def test_full_inventory_keeps_existing_fields_and_disambiguates_same_named_projects
    parent = task('parent', 'Book trip')
    child = task('child', 'Call hotel', parent: 'parent').merge(
      'priority' => 3, 'due' => { 'string' => 'tomorrow' }, 'deadline' => { 'date' => '2026-09-25' })
    other = task('other', 'Call hotel', project: 'p2')
    api = InventoryAPI.new(tasks: [child, parent, other], projects: projects)
    output = run_summary(['list'], api)

    assert_includes output, 'child [P2] Call hotel  (due: tomorrow)  (deadline: 2026-09-25)  [computer]'
    assert_includes output, 'Project: p1 "Trip"; Parent: parent "Book trip"'
    assert_includes output, 'Project: p2 "Trip"; Parent: none'
    assert_equal %w[tasks projects], api.calls
  end

  def test_filtered_queues_fetch_one_inventory_for_all_missing_parents
    [%w[list --filter p3], ['waiting'], ['overdue'], ['dusty']].each do |argv|
      parent = task('parent', 'Book trip')
      children = 30.times.map { |i| task("child#{i}", 'Call hotel', parent: 'parent') }
      api = InventoryAPI.new(tasks: [parent, *children], selected: children, projects: projects)
      output = run_summary(argv, api)

      assert_equal 30, output.scan('Parent: parent "Book trip"').size
      refute_includes output, 'parent [P3] Book trip'
      assert_equal 1, api.calls.count('tasks'), argv.inspect
      assert_equal 1, api.calls.count('projects'), argv.inspect
      assert_equal 3, api.calls.size, argv.inspect
    end
  end

  def test_filtered_inventory_with_parent_needs_no_extra_task_fetch
    tasks = [task('parent', 'Book trip'), task('child', 'Call hotel', parent: 'parent')]
    api = InventoryAPI.new(tasks: tasks, projects: projects)
    output = run_summary(%w[list --filter p3], api)

    assert_includes output, 'Parent: parent "Book trip"'
    refute_includes api.calls, 'tasks'
    assert_equal 2, api.calls.size
  end

  def test_filtered_rows_take_precedence_over_the_supplemental_inventory
    selected = [task('parent', 'Current title'), task('a', 'Child A', parent: 'parent'),
                task('b', 'Child B', parent: 'other-parent')]
    inventory = [task('parent', 'Older title'), task('other-parent', 'Other commitment')]
    api = InventoryAPI.new(tasks: inventory, selected: selected, projects: projects)
    output = run_summary(%w[list --filter p3], api)

    assert_includes output, 'Parent: parent "Current title"'
    assert_includes output, 'Parent: other-parent "Other commitment"'
    refute_includes output, 'Older title'
    assert_equal 1, api.calls.count('tasks')
  end

  def test_context_lookup_failure_does_not_present_partial_inventory_as_complete
    api = InventoryAPI.new(tasks: [task('a', 'Read map')], projects: projects)
    original_get = api.method(:get)
    api.define_singleton_method(:get) do |path|
      raise GTD::Action::ApiClient::ApiError, 'Projects unavailable' if path == 'projects'

      original_get.call(path)
    end
    GTD::Action::ApiClient.stub :new, api do
      output = capture_io do
        assert_raises(GTD::Action::ApiClient::ApiError) { GTD::Action::CLI.new(['list']).run }
      end.first
      assert_empty output
    end
  end

  def test_missing_references_keep_ids_without_claiming_they_are_deleted
    tasks = [task('child', 'Call hotel', project: 'gone-project', parent: 'gone-parent'),
             task('root', 'Read map', project: nil)]
    [[], %w[--filter p3]].each do |args|
      api = InventoryAPI.new(tasks: tasks, projects: projects)
      output = run_summary(['list', *args], api)

      assert_includes output, 'Project: gone-project (unavailable); Parent: gone-parent (unavailable)'
      assert_includes output, 'Project: (unavailable); Parent: none'
      assert_equal 1, api.calls.count('tasks')
    end
  end

  def test_duplicate_groups_reuse_complete_inventory_for_unprinted_parents
    tasks = [task('parent', 'Book trip'), task('a', 'Call hotel', parent: 'parent'),
             task('b', 'call Hotel!', project: 'p2')]
    api = InventoryAPI.new(tasks: tasks, projects: projects)
    output = run_summary(['duplicates'], api)

    assert_includes output, 'Project: p1 "Trip"; Parent: parent "Book trip"'
    assert_includes output, 'Project: p2 "Trip"; Parent: none'
    refute_includes output, 'parent [P3] Book trip'
    assert_equal %w[tasks projects], api.calls
  end

  def test_inbox_reuses_projects_and_keeps_description_comments_and_attachments
    parent = task('parent', 'Book trip', project: 'inbox')
    child = task('child', 'Call hotel', project: 'inbox', parent: 'parent').merge('description' => "Keep link\nhttps://example.com")
    comments = { 'comments?task_id=child' => [{ 'id' => 'c1', 'posted_at' => '2026-09-06', 'content' => 'Supporting note',
      'file_attachment' => { 'file_name' => 'map.pdf', 'file_type' => 'application/pdf', 'file_url' => 'https://example.com/map.pdf' } }] }
    api = InventoryAPI.new(tasks: [parent, child], selected: [child], projects: projects, comments: comments)
    output = run_summary(['inbox'], api)

    assert_includes output, 'Project: inbox "Inbox"; Parent: parent "Book trip"'
    assert_includes output, "  Description: Keep link\n  https://example.com"
    assert_includes output, 'c1 [2026-09-06] Supporting note'
    assert_includes output, 'Attachment URL: https://example.com/map.pdf'
    assert_equal 1, api.calls.count('projects')
    assert_equal 1, api.calls.count('tasks')
    assert_equal 4, api.calls.size
  end

  def test_empty_queues_do_not_fetch_context
    [['list'], %w[list --filter p3], ['waiting'], ['overdue'], ['dusty'], ['duplicates']].each do |argv|
      api = InventoryAPI.new(tasks: [], projects: projects)
      run_summary(argv, api)
      assert_equal 1, api.calls.size, argv.inspect
    end
  end

  def test_reference_text_is_quoted_so_multiline_names_do_not_create_false_rows
    parent = task('parent', "Book trip\nnext line")
    api = InventoryAPI.new(tasks: [parent, task('child', 'Call hotel', parent: 'parent')],
                           projects: [{ 'id' => 'p1', 'name' => "Trip\nother line" }])
    output = run_summary(['list'], api)
    assert_includes output, 'Project: p1 "Trip\nother line"; Parent: parent "Book trip\nnext line"'
  end
end
