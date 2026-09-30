require 'test_helper'
require_relative '../../../../lib/gtd/board/agents'

class GTD::Board::GathererContractTest < Minitest::Test
  SOURCES = %w[email filesystem tickler todoist].freeze
  REFERENCES = '.agents/skills/process-inbox/references'.freeze

  def test_board_and_chat_gatherers_share_source_rules_with_separate_delivery_tools
    SOURCES.each do |source|
      reference = "#{REFERENCES}/gather-#{source}.md"
      assert File.file?(File.join(project_root, reference))
      board = GTD::Board::Agent.load(File.join(project_root, ".pi/agents/gatherer-#{source}.md"))
      chat = GTD::Board::Agent.load(File.join(project_root, ".pi/agents/gatherer-chat-#{source}.md"))

      assert_includes board.includes, reference
      assert_includes board.includes, "#{REFERENCES}/gathering.md"
      assert_includes board.system_prompt, File.read(File.join(project_root, reference))
      assert_includes chat.prompt, reference
      assert_includes chat.prompt, "#{REFERENCES}/gathering.md"
      assert_includes board.tools, 'card_create'
      refute chat.tools.any? { |tool| tool.start_with?('card_') }
      assert_includes chat.prompt, 'coverage'
    end
  end
end
