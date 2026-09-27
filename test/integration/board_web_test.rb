require 'test_helper'
require 'rack/mock'
require 'tmpdir'
require_relative '../../lib/gtd/board/web'

class BoardWebTest < Minitest::Test
  def test_message_for_a_stale_card_is_rejected_without_creating_a_command
    Dir.mktmpdir do |dir|
      with_env('GTD_BOARD_ROOT', dir) do
        response = Rack::MockRequest.new(GTD::Board::Web).post(
          '/cards/stale-card/message',
          'CONTENT_TYPE' => 'application/x-www-form-urlencoded',
          input: 'text=hello'
        )

        assert_equal 409, response.status
        refute_path_exists File.join(dir, 'cards', 'stale-card')
      end
    end
  end
end
