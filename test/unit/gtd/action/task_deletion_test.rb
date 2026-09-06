require 'test_helper'
require_relative '../../../../lib/gtd/action/cli'

class GTD::Action::TaskDeletionTest < Minitest::Test
  def setup
    @tasks = [
      { 'id' => 'grandchild', 'parent_id' => 'child', 'content' => 'Keep nested work' },
      { 'id' => 'parent', 'content' => 'Duplicate parent' },
      { 'id' => 'child', 'parent_id' => 'parent', 'content' => 'Keep direct work' },
      { 'id' => 'unrelated', 'parent_id' => 'elsewhere', 'content' => 'Unrelated work' }
    ]
  end

  def test_delete_and_alias_refuse_unacknowledged_descendants_without_a_receipt
    %w[delete d].each do |command|
      with_api do
        cli = GTD::Action::CLI.new([command, '--id', 'parent'])
        GTD::Mutation.stub :record, ->(**) { flunk 'A refused deletion must not emit a success receipt' } do
          error = assert_raises(GTD::Action::Error) { cli.run }
          assert_match(/2 active descendants/, error.message)
          assert_match(/child.*Keep direct work.*parent: parent/, error.message)
          assert_match(/grandchild.*Keep nested work.*parent: child/, error.message)
          assert_match(/--expect-descendants/, error.message)
          refute_match(/Unrelated work/, error.message)
        end
      end
    end
  end

  def test_delete_accepts_only_the_exact_descendant_set_regardless_of_order
    with_api do |api|
      api.expect :delete, nil, ['tasks/parent']
      api.expect :task_url, 'https://todoist.com/showTask?id=parent', ['parent']
      cli = GTD::Action::CLI.new(['delete', '--id', 'parent', '--expect-descendants', ' grandchild, child '])
      assert_match(/showTask\?id=parent/, capture_io { assert_equal 0, cli.run }.first)
    end
  end

  def test_delete_refuses_missing_extra_or_changed_descendant_ids
    ['child', 'child,grandchild,extra', 'child,replaced-grandchild'].each do |expected|
      with_api do
        cli = GTD::Action::CLI.new(['delete', '--id', 'parent', '--expect-descendants', expected])
        error = assert_raises(GTD::Action::Error) { cli.run }
        assert_match(/deletion refused/, error.message)
        assert_match(/grandchild/, error.message)
      end
    end
  end

  def test_delete_refuses_stale_acknowledgement_when_descendants_have_disappeared
    with_api([]) do
      cli = GTD::Action::CLI.new(['delete', '--id', 'parent', '--expect-descendants', 'child'])
      assert_match(/0 active descendants/, assert_raises(GTD::Action::Error) { cli.run }.message)
    end
  end

  def test_invalid_acknowledgement_is_rejected_before_any_api_call
    ['', ' ', 'child,', ',child', 'child,,grandchild', 'child,child'].each do |expected|
      api = Minitest::Mock.new
      GTD::Action::ApiClient.stub :new, api do
        error = assert_raises(ArgumentError) do
          GTD::Action::CLI.new(['delete', '--id', 'parent', '--expect-descendants', expected]).run
        end
        assert_match(/nonempty, unique IDs/, error.message)
      end
      api.verify
    end
  end

  def test_uri_delimiters_and_escapes_are_rejected_before_any_api_call
    ['parent#ignored', 'parent?ignored', '%70arent', 'parent/child', '../parent', 'parent ', ''].each do |id|
      api = Minitest::Mock.new
      GTD::Action::ApiClient.stub :new, api do
        error = assert_raises(ArgumentError) { GTD::Action::CLI.new(['delete', '--id', id]).run }
        assert_match(/task ID must contain only/, error.message)
      end
      api.verify
    end
  end

  def test_inventory_failure_prevents_deletion
    api = Minitest::Mock.new
    api.expect(:get, nil) do |path|
      assert_equal 'tasks', path
      raise GTD::Action::ApiClient::ApiError, 'inventory unavailable'
    end
    GTD::Action::ApiClient.stub :new, api do
      assert_raises(GTD::Action::ApiClient::ApiError) { GTD::Action::CLI.new(['delete', '--id', 'parent']).run }
    end
  end

  def test_descendant_acknowledgement_is_not_valid_for_other_commands
    assert_raises(ArgumentError) do
      GTD::Action::CLI.new(['complete', '--id', 'parent', '--expect-descendants', 'child'])
    end
  end

  private

  def with_api(tasks = @tasks)
    api = Minitest::Mock.new
    api.expect :get, tasks, ['tasks']
    GTD::Action::ApiClient.stub(:new, api) { yield api }
    api.verify
  end
end
