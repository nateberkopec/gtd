require 'test_helper'
require_relative '../../../../lib/gtd/action/api_client'
require 'json'
require 'tempfile'

class GTD::Action::ApiClientTest < Minitest::Test
  def setup
    @temp_config = Tempfile.new(['todoist_config', '.json'])
    @temp_config.write({ token: 'test_token_123' }.to_json)
    @temp_config.close

    @client = GTD::Action::ApiClient.new
    @client.config_path = @temp_config.path
  end

  def teardown
    @temp_config.unlink
  end

  def test_loads_token_from_config
    with_env('TODOIST_API_TOKEN', nil) do
      @client.stub :load_token_from_fnox, nil do
        assert_equal 'test_token_123', @client.send(:token)
      end
    end
  end

  def test_loads_token_from_env_before_fnox_and_config
    with_env('TODOIST_API_TOKEN', 'env_token_123') do
      @client.stub :load_token_from_fnox, 'fnox_token_456' do
        assert_equal 'env_token_123', @client.send(:token)
      end
    end
  end

  def test_loads_token_from_fnox_before_config
    with_env('TODOIST_API_TOKEN', nil) do
      client = GTD::Action::ApiClient.new
      client.config_path = '/nonexistent/path'

      client.stub :load_token_from_fnox, 'fnox_token_456' do
        assert_equal 'fnox_token_456', client.send(:token)
      end
    end
  end

  def test_task_url_format
    assert_equal 'https://todoist.com/showTask?id=12345', @client.task_url('12345')
  end

  def test_project_url_format
    assert_equal 'https://todoist.com/showProject?id=67890', @client.project_url('67890')
  end

  def test_lookup_project_id_returns_id_when_found
    projects = [{ 'id' => '111', 'name' => 'Work' }, { 'id' => '222', 'name' => 'Personal' }]

    @client.stub :get, projects do
      assert_equal '111', @client.lookup_project_id('Work')
    end
  end

  def test_lookup_section_id_returns_id_when_found
    sections = [{ 'id' => '555', 'name' => 'Active' }, { 'id' => '666', 'name' => 'Waiting' }]

    @client.stub :lookup_project_id, '111' do
      @client.stub :get_with_params, sections do
        assert_equal '555', @client.lookup_section_id('Work', 'Active')
      end
    end
  end

  def test_get_with_params_encodes_query
    captured_path = nil

    @client.stub :get, ->(path) {
      captured_path = path
      []
    } do
      @client.get_with_params('tasks/filter', query: '##Inbox', limit: 5)
    end

    assert_equal 'tasks/filter?query=%23%23Inbox&limit=5', captured_path
  end

  def test_get_paginates_items_responses
    first = { 'items' => [{ 'id' => '1' }], 'next_cursor' => 'next-token' }
    second = { 'items' => [{ 'id' => '2' }], 'next_cursor' => nil }
    calls = []

    @client.stub :request, ->(_method, path, _payload = nil) {
      calls << path
      calls.length == 1 ? first : second
    } do
      result = @client.get('tasks/completed/by_completion_date?since=2026-01-01T00:00:00Z&until=2026-02-01T00:00:00Z')
      assert_equal ['1', '2'], result.map { |item| item['id'] }
    end

    assert_match(/cursor=next-token/, calls[1])
  end

  def test_raises_error_when_config_missing
    with_env('TODOIST_API_TOKEN', nil) do
      client = GTD::Action::ApiClient.new
      client.config_path = '/nonexistent/path'

      client.stub :load_token_from_fnox, nil do
        error = assert_raises(GTD::Action::ApiClient::ApiError) { client.send(:load_token) }
        assert_match(/Failed to load Todoist token/, error.message)
      end
    end
  end
end
