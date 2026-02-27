require 'test_helper'
require_relative '../../../../lib/gtd/ynab/formatters'

class GTD::YNAB::FormattersTest < Minitest::Test
  def test_amount_formats_negative_milliunits
    assert_equal '-$58.35', GTD::YNAB::Formatters.amount(-58_350)
  end

  def test_amount_formats_positive_milliunits
    assert_equal '$12.00', GTD::YNAB::Formatters.amount(12_000)
  end

  def test_date_passes_through_value
    assert_equal '2026-02-20', GTD::YNAB::Formatters.date('2026-02-20')
  end
end
