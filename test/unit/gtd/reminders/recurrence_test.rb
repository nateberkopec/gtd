require 'test_helper'
require_relative '../../../../lib/gtd/reminders/cli'

class GTD::Reminders::RecurrenceTest < Minitest::Test
  def rrule(phrase)
    GTD::Reminders::Recurrence.to_rrule(phrase)
  end

  def test_simple_frequencies
    assert_equal 'FREQ=DAILY', rrule('daily')
    assert_equal 'FREQ=WEEKLY', rrule('Weekly')
    assert_equal 'FREQ=MONTHLY', rrule('monthly')
    assert_equal 'FREQ=YEARLY', rrule('yearly')
    assert_equal 'FREQ=YEARLY', rrule('annually')
  end

  def test_every_n_units
    assert_equal 'FREQ=WEEKLY;INTERVAL=2', rrule('every 2 weeks')
    assert_equal 'FREQ=MONTHLY;INTERVAL=3', rrule('every 3 months')
    assert_equal 'FREQ=DAILY', rrule('every day')
    assert_equal 'FREQ=YEARLY', rrule('every year')
  end

  def test_every_weekday
    assert_equal 'FREQ=WEEKLY;BYDAY=FR', rrule('every friday')
    assert_equal 'FREQ=WEEKLY;INTERVAL=2;BYDAY=MO', rrule('every 2 mondays')
  end

  def test_weekly_on_days
    assert_equal 'FREQ=WEEKLY;BYDAY=MO,WE,FR', rrule('weekly on mon,wed,fri')
    assert_equal 'FREQ=WEEKLY;BYDAY=MO,WE', rrule('weekly on monday, wednesday')
    assert_equal 'FREQ=WEEKLY;INTERVAL=2;BYDAY=TU', rrule('every 2 weeks on tue')
  end

  def test_monthly_on_days
    assert_equal 'FREQ=MONTHLY;BYMONTHDAY=1,15', rrule('monthly on 1,15')
  end

  def test_end_conditions
    assert_equal 'FREQ=DAILY;UNTIL=2026-12-31', rrule('daily until 2026-12-31')
    assert_equal 'FREQ=WEEKLY;COUNT=10', rrule('weekly 10 times')
    assert_equal 'FREQ=MONTHLY;INTERVAL=2;BYMONTHDAY=1;COUNT=6', rrule('every 2 months on 1 6 times')
  end

  def test_raw_rrule_is_normalized_and_validated
    assert_equal 'FREQ=WEEKLY;INTERVAL=2;BYDAY=MO', rrule('freq=weekly;interval=2;byday=mo')

    error = assert_raises(GTD::Reminders::Recurrence::InvalidRule) { rrule('FREQ=WEEKLY;BYSETPOS=1') }
    assert_match /unsupported RRULE key 'BYSETPOS'/, error.message
  end

  def test_rejects_bad_phrases_with_usage
    ['sometimes', 'every', 'every 2', 'weekly on 15', 'monthly on mon', 'daily until tomorrow',
     'weekly 3', 'daily until 2026-01-01 3 times', ''].each do |phrase|
      error = assert_raises(GTD::Reminders::Recurrence::InvalidRule, phrase) { rrule(phrase) }
      assert_match /Recurrence rules:/, error.message
    end
  end
end
