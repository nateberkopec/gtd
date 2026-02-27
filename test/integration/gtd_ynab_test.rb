require 'test_helper'

class GtdYnabIntegrationTest < Minitest::Test
  def setup
    @tool_path = File.join(project_root, 'tools', 'gtd-ynab')
  end

  def test_help_displays_usage
    output = `ruby #{@tool_path} help`
    assert $?.success?
    assert_match /gtd-ynab - YNAB transaction categorization pipeline/, output
    assert_match /Commands:/, output
  end

  def test_no_command_displays_help
    output = `ruby #{@tool_path}`
    assert $?.success?
    assert_match /gtd-ynab - YNAB transaction categorization pipeline/, output
  end

  def test_unknown_command_shows_error
    output = `ruby #{@tool_path} badcmd 2>&1`
    refute $?.success?
    assert_match /Unknown command: badcmd/, output
    assert_match /Run 'gtd-ynab help' for usage/, output
  end

  def test_categorize_without_txn_id_shows_error
    output = `ruby #{@tool_path} categorize 2>&1`
    refute $?.success?
    assert_match /transaction ID required/, output
  end
end
