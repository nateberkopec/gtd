require 'test_helper'
require 'tmpdir'
require_relative '../../../../lib/gtd/ynab/cli'

class GTD::YNAB::CLITest < Minitest::Test
  def test_help_displays_usage_by_default
    output = capture_io { GTD::YNAB::CLI.new([]).run }.first
    assert_match /gtd-ynab - YNAB transaction categorization pipeline/, output
    assert_match /Commands:/, output
  end

  def test_fetch_writes_transactions_file
    dir = Dir.mktmpdir
    output_path = File.join(dir, 'transactions.json')
    transactions = [{ 'id' => 'txn-1' }]
    api_mock = Minitest::Mock.new
    api_mock.expect :fetch_unapproved_transactions, transactions

    GTD::YNAB::ApiClient.stub :new, api_mock do
      capture_io { GTD::YNAB::CLI.new(['fetch', '--output', output_path]).run }
    end

    assert_equal transactions, JSON.parse(File.read(output_path))
    api_mock.verify
  end

  def test_categorize_updates_transaction_decision
    dir = Dir.mktmpdir
    file_path = File.join(dir, 'suggested.json')
    File.write(file_path, JSON.generate([{ 'id' => 'txn-1' }]))

    GTD::YNAB::CLI.new(['categorize', 'txn-1', 'cat-1', '--file', file_path]).run

    transaction = JSON.parse(File.read(file_path)).first
    assert_equal 'categorize', transaction.dig('decision', 'action')
    assert_equal 'cat-1', transaction.dig('decision', 'category_id')
  end

  def test_review_prints_pending_transactions
    dir = Dir.mktmpdir
    file_path = File.join(dir, 'suggested.json')
    File.write(file_path, JSON.generate([{ 'id' => 'txn-1', 'date' => '2026-02-20', 'payee_name' => 'Queen Sheba', 'amount' => -58_350 }]))

    output = capture_io { GTD::YNAB::CLI.new(['review', '--file', file_path]).run }.first

    assert_match /Processed: 0 \/ 1/, output
    assert_match /txn-1/, output
  end

  def test_submit_sends_updates_to_api
    dir = Dir.mktmpdir
    file_path = File.join(dir, 'suggested.json')
    transactions = [{ 'id' => 'txn-1', 'decision' => { 'action' => 'approve', 'category_id' => 'cat-1' } }]
    File.write(file_path, JSON.generate(transactions))

    api_mock = Minitest::Mock.new
    api_mock.expect :submit_updates, nil, [[{ 'id' => 'txn-1', 'approved' => true, 'category_id' => 'cat-1' }]]

    GTD::YNAB::ApiClient.stub :new, api_mock do
      capture_io { GTD::YNAB::CLI.new(['submit', '--file', file_path]).run }
    end

    api_mock.verify
  end
end
