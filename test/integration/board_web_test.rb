require 'test_helper'
require 'rack/mock'
require 'tmpdir'
require_relative '../../lib/gtd/board/web'

class BoardWebTest < Minitest::Test
  def test_choice_is_a_submit_input_and_accepts_an_empty_note
    Dir.mktmpdir do |dir|
      with_env('GTD_BOARD_ROOT', dir) do
        root = GTD::Board::Root.new(dir).prepare
        card = GTD::Board::Card.create(
          root,
          {'state' => 'needs_me', 'title' => 'Choose', 'buttons' => [{'label' => 'Archive', 'prompt' => 'Archive it'}]},
          owner: {}
        )
        app = Rack::MockRequest.new(GTD::Board::Web)

        page = app.get('/')
        assert_match %r{<button type="submit" class="act suggested" form="reply-#{card.id}" formaction="/cards/#{card.id}/act" formmethod="post" name="button" value="Archive"}, page.body
        assert_match %r{<script src="/board\.js\?v=\d+"></script>}, page.body

        response = app.post(
          "/cards/#{card.id}/act",
          'CONTENT_TYPE' => 'application/x-www-form-urlencoded',
          input: 'button=Archive&text='
        )

        assert_equal 200, response.status
        command_path = Dir[File.join(card.dir, 'commands', '*.json')].fetch(0)
        assert_equal({'type' => 'act', 'button' => 'Archive', 'text' => '', 'card' => card.id}, JSON.parse(File.read(command_path)))
      end
    end
  end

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
