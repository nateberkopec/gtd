require 'test_helper'
require_relative '../../../../lib/gtd/ynab/categorizer'

class GTD::YNAB::CategorizerTest < Minitest::Test
  def setup
    @transactions = [
      {
        'id' => 'txn-1',
        'ynab_category' => 'Uncategorized',
        'ynab_category_id' => nil,
        'suggestions' => [
          { 'label' => 'claude', 'category' => 'Fun', 'category_id' => 'cat-fun' }
        ]
      },
      {
        'id' => 'txn-2',
        'ynab_category' => 'Subscriptions',
        'ynab_category_id' => 'cat-subs'
      }
    ]
    @categorizer = GTD::YNAB::Categorizer.new(@transactions)
  end

  def test_categorize_records_decision
    @categorizer.categorize('txn-1', 'cat-fun')

    decision = @transactions[0]['decision']
    assert_equal 'categorize', decision['action']
    assert_equal 'cat-fun', decision['category_id']
    assert_equal 'Fun', decision['category']
    assert_equal 'claude', decision['source']
  end

  def test_approve_records_ynab_decision
    @categorizer.approve('txn-2')

    decision = @transactions[1]['decision']
    assert_equal 'approve', decision['action']
    assert_equal 'cat-subs', decision['category_id']
    assert_equal 'Subscriptions', decision['category']
  end

  def test_skip_records_skip_decision
    @categorizer.skip('txn-1')
    assert_equal 'skip', @transactions[0].dig('decision', 'action')
  end

  def test_updates_for_submit_only_includes_categorize_and_approve
    @categorizer.categorize('txn-1', 'cat-fun')
    @categorizer.approve('txn-2')

    updates = @categorizer.updates_for_submit
    assert_equal 2, updates.length
    assert_equal({ 'id' => 'txn-1', 'approved' => true, 'category_id' => 'cat-fun' }, updates[0])
    assert_equal({ 'id' => 'txn-2', 'approved' => true, 'category_id' => 'cat-subs' }, updates[1])
  end

  def test_summary_reports_counts
    @categorizer.categorize('txn-1', 'cat-fun')
    @categorizer.skip('txn-2')

    summary = @categorizer.summary
    assert_equal 2, summary[:processed]
    assert_equal 1, summary[:categorized]
    assert_equal 0, summary[:approved_only]
    assert_equal 1, summary[:skipped]
    assert_equal 0, summary[:pending]
  end
end
