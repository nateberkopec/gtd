# Preloaded into gtd-action integration tests (ruby -r) so the CLI never reaches
# the real Todoist API. Answers the read-only endpoints the tests exercise with
# canned data and fails loudly on anything else.
require 'net/http'
require 'json'

module FakeTodoist
  RESPONSES = {
    '/api/v1/projects' => [
      { 'id' => '1', 'name' => 'Work', 'parent_id' => nil },
      { 'id' => '2', 'name' => 'Personal', 'parent_id' => nil }
    ],
    '/api/v1/labels' => [
      { 'id' => 'l1', 'name' => 'office' },
      { 'id' => 'l2', 'name' => 'computer' }
    ],
    '/api/v1/tasks' => [
      { 'id' => 't1', 'project_id' => '1', 'content' => 'Fake task', 'priority' => 2, 'labels' => [] },
      { 'id' => 't2', 'project_id' => '1', 'parent_id' => 't1', 'content' => 'Keep this subtask', 'priority' => 2, 'labels' => [] }
    ]
  }.freeze

  def self.response_for(request)
    raise "fake_todoist: unexpected #{request.method} #{request.path}" unless request.method == 'GET'

    path = request.path.split('?').first
    results = RESPONSES.fetch(path) { raise "fake_todoist: no canned response for GET #{path}" }

    response = Net::HTTPOK.new('1.1', '200', 'OK')
    response.instance_variable_set(:@read, true)
    response.body = { 'results' => results, 'next_cursor' => nil }.to_json
    response
  end
end

class Net::HTTP
  def request(req, _body = nil)
    FakeTodoist.response_for(req)
  end
end
