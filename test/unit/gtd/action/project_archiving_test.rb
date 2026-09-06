require 'test_helper'
require_relative '../../../../lib/gtd/action/cli'

class GTD::Action::ProjectArchivingTest < Minitest::Test
  def test_archive_and_unarchive_target_exact_ids_and_record_project_receipts
    %w[archive unarchive].each do |action|
      [%w[p1], %w[--id p1]].each do |args|
        api = Minitest::Mock.new
        api.expect :post, nil, ["projects/p1/#{action}"]
        api.expect :project_url, 'https://todoist.com/showProject?id=p1', ['p1']
        GTD::Action::ApiClient.stub :new, api do
          output = capture_io { assert_equal 0, GTD::Action::CLI.new(["project-#{action}", *args, '--receipt-json']).run }.first
          receipt = JSON.parse(output.lines.last)
          assert_equal 'project', receipt['resource_type']
          assert_equal 'p1', receipt['resource_id']
          assert_equal "project-#{action}", receipt['action']
        end
        api.verify
      end
    end
  end

  def test_invalid_arguments_do_not_call_api_or_record_receipts
    %w[project-archive project-unarchive].each do |command|
      [[], %w[p1 p2], %w[p1 --id p2], %w[--id], %w[--id p1 --name other], ['../tasks/t1'], ['p1?x=1']].each do |args|
        api = Minitest::Mock.new
        GTD::Action::ApiClient.stub :new, api do
          GTD::Mutation.stub :record, ->(**) { flunk 'invalid operation recorded success' } do
            assert_raises(ArgumentError) { GTD::Action::CLI.new([command, *args]).run }
          end
        end
        api.verify
      end
    end
  end

  def test_backend_failure_does_not_record_success
    api = Object.new
    def api.post(*) = raise(GTD::Action::ApiClient::ApiError, 'failed')
    GTD::Action::ApiClient.stub :new, api do
      GTD::Mutation.stub :record, ->(**) { flunk 'failed operation recorded success' } do
        assert_raises(GTD::Action::ApiClient::ApiError) { GTD::Action::CLI.new(%w[project-archive p1]).run }
      end
    end
  end

  def test_project_show_displays_archived_state
    [true, false].each do |archived|
      api = Minitest::Mock.new
      api.expect :get, { 'id' => 'p1', 'name' => 'Project', 'is_archived' => archived }, ['projects/p1']
      GTD::Action::ApiClient.stub :new, api do
        assert_includes capture_io { GTD::Action::CLI.new(%w[project-show p1]).run }.first, "Archived: #{archived}"
      end
      api.verify
    end
  end
end
