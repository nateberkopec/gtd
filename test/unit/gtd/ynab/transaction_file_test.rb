require 'test_helper'
require 'tmpdir'
require_relative '../../../../lib/gtd/ynab/errors'
require_relative '../../../../lib/gtd/ynab/transaction_file'

class GTD::YNAB::TransactionFileTest < Minitest::Test
  def test_read_returns_empty_array_when_file_missing
    path = File.join(Dir.mktmpdir, 'missing.json')
    file = GTD::YNAB::TransactionFile.new(path)

    assert_equal [], file.read
  end

  def test_write_and_read_round_trip
    dir = Dir.mktmpdir
    path = File.join(dir, 'transactions.json')
    transactions = [{ 'id' => 't1', 'amount' => -1000 }]

    file = GTD::YNAB::TransactionFile.new(path)
    file.write(transactions)

    assert_equal transactions, file.read
  end

  def test_read_raises_for_non_array_json
    dir = Dir.mktmpdir
    path = File.join(dir, 'transactions.json')
    File.write(path, '{"id":"bad"}')

    file = GTD::YNAB::TransactionFile.new(path)
    error = assert_raises(GTD::YNAB::Error) { file.read }
    assert_match /JSON array/, error.message
  end
end
