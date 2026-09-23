require 'test_helper'
require 'tmpdir'
require 'fileutils'
require 'open3'
require 'json'
require_relative '../../lib/gtd/calendar/cli'

class GtdCalendarAdapterIntegrationTest < Minitest::Test
  def setup
    begin
      GTD::Calendar::CLI.new([]).send(:khal_python)
    rescue GTD::Calendar::Error => e
      skip "Pinned khal environment unavailable: #{e.message}"
    end
    @dir = Dir.mktmpdir('gtd-calendar-test')
    @config = File.join(@dir, 'config')
    @tool = File.join(project_root, 'tools/gtd-calendar')
    names = ['Calendar', 'Schedule', 'Nate (Speedshop)', 'ReadOnly', 'lillianrusing@gmail.com']
    config = "[calendars]\n"
    names.each_with_index do |name, index|
      path = File.join(@dir, "calendar#{index}")
      FileUtils.mkdir_p(path)
      File.write(File.join(path, 'event.ics'), event_ics)
      config += "[[#{name}]]\npath = #{path}\nreadonly = #{name == 'ReadOnly' ? 'True' : 'False'}\n"
    end
    config += "[sqlite]\npath = #{@dir}/calendar.db\n[locale]\nlocal_timezone = Asia/Tokyo\ndefault_timezone = Asia/Tokyo\n[default]\ndefault_calendar = Calendar\n"
    File.write(@config, config)
  end

  def teardown
    FileUtils.remove_entry(@dir) if @dir
  end

  def event_ics(extra: '', start: 'DTSTART:20260906T010000Z', ending: 'DTEND:20260906T020000Z')
    "BEGIN:VCALENDAR\nVERSION:2.0\nPRODID:-//GTD test//EN\nBEGIN:VEVENT\nUID:event-uid\nDTSTAMP:20260101T000000Z\n#{start}\n#{ending}\nSUMMARY:Original\nDESCRIPTION:Keep description\nLOCATION:Keep location\nX-GTD-TEST:keep\n#{extra}END:VEVENT\nEND:VCALENDAR\n"
  end

  def command(name, *args)
    Open3.capture3({'GTD_AUDIT_LOG' => "#{@dir}/audit.jsonl"}, RbConfig.ruby, @tool, name, '--config', @config, *args)
  end

  def read_event(calendar = 'Calendar')
    output, error, status = command('show', '--calendar', calendar, '--href', 'event.ics')
    assert status.success?, error
    JSON.parse(output)
  end

  def target(event, scope: 'single')
    ['--calendar', event['calendar'], '--href', event['href'], '--uid', event['uid'], '--expect-etag', event['etag'], '--scope', scope]
  end

  def assert_failure(name, *args)
    before = Dir.glob("#{@dir}/calendar*/*.ics").to_h { |path| [path, File.read(path)] }
    output, error, status = command(name, *args)
    refute status.success?, output
    refute_match /"status"\s*:\s*"success"/, output
    refute_empty error
    assert_equal before, before.keys.to_h { |path| [path, File.read(path)] }
    refute File.exist?("#{@dir}/audit.jsonl"), 'Failure recorded success'
    error
  end

  def test_edit_recurrence_rule_in_place
    File.write(File.join(@dir, 'calendar0/event.ics'), event_ics(extra: "RRULE:FREQ=WEEKLY\n"))
    event = read_event
    assert_failure('edit', *target(event, scope: 'series'), '--rrule', 'INVALID')
    output, error, status = command('edit', *target(event, scope: 'series'), '--rrule', 'FREQ=MONTHLY;BYDAY=1MO')
    assert status.success?, error
    updated = read_event
    assert_equal 'FREQ=MONTHLY;BYDAY=1MO', updated['recurrence_rule']
    %w[uid href start end location description].each { |field| assert_equal event[field], updated[field] }
    output, error, status = command('events', '--calendar', 'Calendar', '--from', '2026-10-01', '--to', '2026-12-01')
    assert status.success?, error
    assert_equal %w[2026-10-05 2026-11-02], JSON.parse(output).map { |item| item['start'][0, 10] }.sort
  end

  def test_create_timed_and_all_day_events_without_prompts
    output, error, status = command('create', '--calendar', 'Calendar', '--summary', 'Toyota inspection', '--start', '2026-09-30T14:50', '--end', '2026-09-30T15:30', '--timezone', 'Asia/Tokyo', '--description', 'Arrive ten minutes early')
    assert status.success?, error
    created = JSON.parse(output)
    assert_equal 'Toyota inspection', created['summary']
    assert_equal '2026-09-30T14:50:00+09:00', created['start']
    assert_equal '2026-09-30T15:30:00+09:00', created['end']
    assert_equal 'Arrive ten minutes early', created['description']
    assert_equal created, read_event.merge(created) { |_key, _old, new| new } if created['href'] == 'event.ics'
    output, error, status = command('show', '--calendar', 'Calendar', '--href', created['href'])
    assert status.success?, error
    assert_equal created['uid'], JSON.parse(output)['uid']
    assert_equal 2, Dir.glob("#{@dir}/calendar0/*.ics").size
    receipt = JSON.parse(File.readlines("#{@dir}/audit.jsonl").last)
    assert_equal ['calendar', 'create', created['uid']], receipt.values_at('tool', 'action', 'resource_id')

    output, error, status = command('create', '--calendar', 'Calendar', '--summary', 'Silver Week', '--start', '2026-09-19', '--end', '2026-09-21')
    assert status.success?, error
    allday = JSON.parse(output)
    assert_equal '2026-09-19', allday['start']
    assert_equal '2026-09-21', allday['end']
    assert allday['end_inclusive']
  end

  def test_create_rejects_bad_times_managed_and_read_only_calendars
    assert_match(/IANA --timezone/, assert_failure('create', '--calendar', 'Calendar', '--summary', 'X', '--start', '2026-09-30T14:50', '--end', '2026-09-30T15:30'))
    assert_match(/after --start/, assert_failure('create', '--calendar', 'Calendar', '--summary', 'X', '--start', '2026-09-30T15:30', '--end', '2026-09-30T14:50', '--timezone', 'Asia/Tokyo'))
    assert_match(/explicit user approval/, assert_failure('create', '--calendar', 'Schedule', '--summary', 'X', '--start', '2026-09-30', '--end', '2026-09-30'))
    assert_match(/read-only/, assert_failure('create', '--calendar', 'ReadOnly', '--summary', 'X', '--start', '2026-09-30', '--end', '2026-09-30'))
    assert_match(/must not be empty/, assert_failure('create', '--calendar', 'Calendar', '--summary', ' ', '--start', '2026-09-30', '--end', '2026-09-30'))
  end

  def test_discover_edit_readback_and_delete_real_khal_storage
    output, error, status = command('calendars')
    assert status.success?, error
    assert JSON.parse(output).find { |cal| cal['calendar'] == 'Schedule' }['approval_required']
    assert JSON.parse(output).find { |cal| cal['calendar'] == 'lillianrusing@gmail.com' }['readonly']
    output, error, status = command('events', '--calendar', 'Calendar', '--from', '2026-09-06', '--to', '2026-09-07')
    assert status.success?, error
    assert_equal ['event.ics'], JSON.parse(output).map { |event| event['href'] }
    event = read_event
    output, error, status = command('edit', *target(event), '--summary', 'Changed', '--start', '2026-09-06T13:00', '--end', '2026-09-06T14:00', '--timezone', 'Asia/Tokyo')
    assert status.success?, error
    changed = read_event
    assert_equal 'Changed', changed['summary']
    assert_equal '2026-09-06T13:00:00+09:00', changed['start']
    assert_equal 'Keep description', changed['description']
    assert_equal 'Keep location', changed['location']
    assert_includes File.read("#{@dir}/calendar0/event.ics"), 'X-GTD-TEST:keep'
    refute_equal event['etag'], changed['etag']
    output, error, status = command('delete', *target(changed))
    assert status.success?, error
    assert JSON.parse(output)['deleted']
    refute File.exist?("#{@dir}/calendar0/event.ics")
    assert File.exist?("#{@dir}/calendar1/event.ics"), 'Deleted event in another calendar'
    refute command('show', '--calendar', 'Calendar', '--href', 'event.ics').last.success?
  end

  def test_rejects_stale_targets_missing_scope_unknown_fields_and_paths
    event = read_event
    assert_match /changed/, assert_failure('delete', *target(event.merge('etag' => 'stale')))
    assert_match /changed/, assert_failure('delete', *target(event.merge('uid' => 'wrong')))
    assert_failure('delete', '--calendar', 'Calendar', '--href', 'event.ics')
    assert_failure('edit', *target(event), '--unexpected', 'value')
    assert_failure('delete', *target(event.merge('href' => '../event.ics')))
    assert_failure('delete', *target(event, scope: 'occurrence'))
    assert_failure('delete', *target(event, scope: 'series'))
    assert_failure('delete', *target(event), '--calendar', 'Schedule')
  end

  def test_read_only_and_managed_calendar_guards
    %w[ReadOnly Schedule].concat(['Nate (Speedshop)', 'lillianrusing@gmail.com']).each do |name|
      event = read_event(name)
      assert_failure('delete', *target(event))
      assert_failure('edit', *target(event), '--summary', 'Changed')
      assert_failure('delete', *target(event), '--allow-managed') if ['ReadOnly', 'lillianrusing@gmail.com'].include?(name)
    end
    output, error, status = command('edit', *target(read_event('Schedule')), '--summary', 'Approved', '--allow-managed')
    assert status.success?, error
    assert_equal 'Approved', JSON.parse(output)['summary']
  end

  def test_time_validation_and_all_day_inclusive_end
    event = read_event
    [[], ['--start', '2026-09-06'], ['--start', '2026-09-06', '--end', '2026-09-06T14:00', '--timezone', 'Asia/Tokyo'], ['--start', '2026-09-06T13:00', '--end', '2026-09-06T14:00'],
     ['--start', '2026-09-06T13:00+00:00', '--end', '2026-09-06T14:00+00:00', '--timezone', 'Asia/Tokyo'],
     ['--start', '2026-11-01T01:30', '--end', '2026-11-01T02:30', '--timezone', 'America/New_York'],
     ['--start', '2026-03-08T02:30', '--end', '2026-03-08T04:00', '--timezone', 'America/New_York']].each do |args|
      assert_failure('edit', *target(event), *args)
    end
    output, error, status = command('edit', *target(event), '--start', '2026-09-08', '--end', '2026-09-09')
    assert status.success?, error
    result = JSON.parse(output)
    assert_equal '2026-09-08', result['start']
    assert_equal '2026-09-09', result['end']
    assert result['end_inclusive']
    assert_includes File.read("#{@dir}/calendar0/event.ics"), 'DTEND;VALUE=DATE:20260910'
  end

  def test_offset_qualified_dst_folds_fail_without_mutation_or_receipt
    event = read_event
    %w[-04:00 -05:00].each do |offset|
      [['2026-11-01T01:30' + offset, '2026-11-01T02:30-05:00'],
       ['2026-11-01T00:30-04:00', '2026-11-01T01:30' + offset]].each do |start, ending|
        error = assert_failure('edit', *target(event), '--start', start, '--end', ending,
                               '--timezone', 'America/New_York', '--receipt-json')
        assert_match /AmbiguousTimeError/, error
        assert_equal event, read_event
      end
    end
  end

  def test_unambiguous_offset_qualified_times_preserve_instants_across_dst_transition
    event = read_event
    output, error, status = command('edit', *target(event), '--start', '2026-11-01T00:30-04:00',
                                    '--end', '2026-11-01T02:30-05:00', '--timezone', 'America/New_York')
    assert status.success?, error
    persisted = read_event
    assert_equal JSON.parse(output), persisted
    assert_equal '2026-11-01T00:30:00-04:00', persisted['start']
    assert_equal '2026-11-01T02:30:00-05:00', persisted['end']
  end

  def test_events_use_half_open_ranges_for_localized_floating_and_all_day_events
    boundaries = {
      'before' => ['20260904T230000', '20260905T000000'],
      'ends_at_from' => ['20260905T230000', '20260906T000000'],
      'overlaps_from' => ['20260905T230000', '20260906T010000'],
      'starts_at_from' => ['20260906T000000', '20260906T010000'],
      'point_at_from' => ['20260906T000000', '20260906T000000'],
      'within' => ['20260906T010000', '20260906T020000'],
      'ends_at_to' => ['20260906T230000', '20260907T000000'],
      'overlaps_to' => ['20260906T230000', '20260907T010000'],
      'spans_range' => ['20260905T000000', '20260908T000000'],
      'starts_at_to' => ['20260907T000000', '20260907T010000']
    }
    expected = ['event.ics']
    {'localized' => ';TZID=Asia/Tokyo', 'floating' => ''}.each do |kind, parameter|
      boundaries.each do |name, (start, ending)|
        id = "#{kind}_#{name}"
        ics = event_ics(start: "DTSTART#{parameter}:#{start}", ending: "DTEND#{parameter}:#{ending}")
        File.write("#{@dir}/calendar0/#{id}.ics", ics.sub('UID:event-uid', "UID:#{id}"))
        expected << "#{id}.ics" unless %w[before ends_at_from starts_at_to].include?(name)
      end
    end
    {'before' => ['20260905', '20260906'], 'within' => ['20260906', '20260907'],
     'after' => ['20260907', '20260908'], 'spans_range' => ['20260905', '20260908']}.each do |name, (start, ending)|
      id = "all_day_#{name}"
      ics = event_ics(start: "DTSTART;VALUE=DATE:#{start}", ending: "DTEND;VALUE=DATE:#{ending}")
      File.write("#{@dir}/calendar0/#{id}.ics", ics.sub('UID:event-uid', "UID:#{id}"))
      expected << "#{id}.ics" if %w[within spans_range].include?(name)
    end
    output, error, status = command('events', '--calendar', 'Calendar', '--from', '2026-09-06', '--to', '2026-09-07')
    assert status.success?, error
    assert_equal expected.sort, JSON.parse(output).map { |event| event['href'] }.sort
  end

  def test_recurring_series_preserves_rule_and_override_and_requires_explicit_scope
    ics = event_ics(extra: "RRULE:FREQ=DAILY;COUNT=3\nEXDATE:20260907T010000Z\n")
    override = "BEGIN:VEVENT\nUID:event-uid\nRECURRENCE-ID:20260908T010000Z\nDTSTART:20260908T030000Z\nDTEND:20260908T040000Z\nSUMMARY:Exception\nEND:VEVENT\n"
    File.write("#{@dir}/calendar0/event.ics", ics.sub('END:VCALENDAR', override + 'END:VCALENDAR'))
    event = read_event
    assert event['recurring']
    assert_equal 'Exception', event['overrides'].first['summary']
    assert_failure('edit', *target(event), '--summary', 'Wrong scope')
    assert_failure('delete', *target(event))
    assert_failure('edit', *target(event, scope: 'series'), '--start', '2026-09-06', '--end', '2026-09-06')
    output, error, status = command('edit', *target(event, scope: 'series'), '--summary', 'Series')
    assert status.success?, error
    updated = JSON.parse(output)
    assert_equal event['recurrence_rule'], updated['recurrence_rule']
    assert_equal event['overrides'], updated['overrides']
    assert_includes File.read("#{@dir}/calendar0/event.ics"), 'EXDATE:20260907T010000Z'
    output, error, status = command('delete', *target(updated, scope: 'series'))
    assert status.success?, error
    refute File.exist?("#{@dir}/calendar0/event.ics")
  end
end
