require 'test_helper'
require_relative '../../../../lib/gtd/board/prompts'

class GTD::Board::PromptsTest < Minitest::Test
  Card = Struct.new(:id, :data) do
    def to_h = data
  end

  def test_proposal_frames_capture_with_task_and_decision_labels
    body = 'BODY_MARKER: preserve the account before deletion'
    card = Card.new('card-1', {'id' => 'card-1', 'capture' => {'text' => body}})

    prompt = GTD::Board::Prompts.propose(card)
    task = GTD::Board::Prompts::PROPOSAL_TASK.strip

    assert_equal 2, prompt.scan(task).size
    assert_operator prompt.index('Decision labels:'), :<, prompt.index(body)
    assert_operator prompt.rindex('Decision labels:'), :>, prompt.index(body)
    assert_includes prompt, "I'm repeating the task and decision labels for clarity:"
  end

  def test_finisher_preserves_board_during_joint_transaction_review
    prompt = GTD::Board::Prompts.finisher
    agent = File.read(File.join(project_root, '.pi/agents/finisher.md'))

    assert_includes prompt, 'Preserve the board while decisions or blockers remain'
    assert_includes prompt, 'resolved or explicitly deferred'
    assert_includes agent, 'card_create, card_update'
    assert_includes agent, 'stop without wiping'
    assert_includes agent, 'fresh complete inventories'
    refute_includes agent, 'Inbox-Completion Snapshot'
  end

  def test_ynab_cards_use_financial_choices_and_distinct_suggestion_sources
    prompt = File.read(File.join(project_root, '.pi/agents/shepherd.md'))
    skill = File.read(File.join(project_root, '.agents/skills/ynab/SKILL.md'))

    assert_includes prompt, '.agents/skills/ynab/SKILL.md'
    assert_includes prompt, '## YNAB Transaction Cards'
    assert_includes prompt, 'awaiting_answer: true'
    assert_includes GTD::Board::Prompts::PROPOSAL_TASK, "ynab skill's category/approval/Defer choices"
    assert_includes skill, '**Agent recommendation:**'
    assert_includes skill, '**YNAB suggestion:**'
    assert_includes skill, '**Payee-history suggestion:**'
    assert_includes skill, 'Not exposed by the API'
    assert_includes skill, 'all pages'
    assert_includes skill, '### Remaining Unapproved Transactions'
    assert_includes skill, 'Categorizing does not implicitly authorize `approved=true`'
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
