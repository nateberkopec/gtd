require 'test_helper'
require_relative '../../../../lib/gtd/board/prompts'

class GTD::Board::PromptsTest < Minitest::Test
  Card = Struct.new(:id, :data) do
    def to_h = data
  end

  def test_proposal_frames_capture_with_task_and_decision_labels
    body = 'BODY_MARKER: preserve the account before deletion'
    card = Card.new('card-1', {'id' => 'card-1', 'capture' => {'text' => body}})

    prompt = GTD::Board::Prompts.propose(card, '')
    task = GTD::Board::Prompts::PROPOSAL_TASK.strip

    assert_equal 2, prompt.scan(task).size
    assert_operator prompt.index('Decision labels:'), :<, prompt.index(body)
    assert_operator prompt.rindex('Decision labels:'), :>, prompt.index(body)
    assert_includes prompt, "I'm repeating the task and decision labels for clarity:"
  end

  def test_shepherd_system_prompt_contains_contrasting_calibration_examples
    prompt = File.read(File.join(project_root, '.pi/agents/shepherd.md'))

    assert_includes prompt, '### Calibration examples'
    assert_includes prompt, '**Blackhole** first'
    assert_includes prompt, '**Calendar** first'
    assert_includes prompt, '**Next action** first'
    assert_includes prompt, '**Project** first'
  end
end
