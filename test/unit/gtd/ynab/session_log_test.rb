require 'test_helper'
require 'tmpdir'
require_relative '../../../../lib/gtd/ynab/session_log'

class GTD::YNAB::SessionLogTest < Minitest::Test
  def test_write_creates_log_file_with_decisions
    dir = Dir.mktmpdir
    transactions = [
      {
        'date' => '2026-02-20',
        'payee_name' => 'Queen Sheba',
        'amount' => -58_350,
        'account_name' => 'C1 Venture',
        'ynab_category' => 'Uncategorized',
        'decision' => {
          'action' => 'categorize',
          'category' => 'Fun',
          'source' => 'claude'
        }
      },
      {
        'date' => '2026-02-19',
        'payee_name' => 'Unknown Merchant',
        'amount' => -5000,
        'account_name' => 'C1 Venture',
        'decision' => { 'action' => 'skip' }
      }
    ]

    path = GTD::YNAB::SessionLog.new(log_dir: dir).write(transactions, at: Time.parse('2026-02-28 14:30:00'))
    content = File.read(path)

    assert_match /YNAB Categorization Session/, content
    assert_match /Queen Sheba/, content
    assert_match /→ Fun \(claude\)/, content
    assert_match /SKIPPED/, content
    assert_match /Potential New Rules/, content
  end
end
