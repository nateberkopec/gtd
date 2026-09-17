require 'test_helper'
require_relative '../../../../lib/gtd/read_review/cli'

class GTD::ReadReview::CLITest < Minitest::Test
  def item(**changes)
    {'id' => 'itm_1', 'title' => 'An article', 'status' => 'queue',
     'processing_status' => 'completed', 'markdown' => '# Full article', 'reading_progress' => 0.25}.merge(changes.transform_keys(&:to_s))
  end

  def stub_matter(response)
    status = nil
    spawn = lambda do |*args, out:, err:|
      output, error, status = response.respond_to?(:call) ? response.call(*args) : response
      out.write(output)
      err.write(error)
      123
    end
    Process.stub :spawn, spawn do
      Process.stub :wait2, ->(pid) { [pid, status] } do
        yield
      end
    end
  end

  def run_backend(argv, expected, response = item)
    receipts = []
    stub_matter ->(*args) {
      assert_equal ['matter', 'items', *expected], args
      [JSON.generate(response), '', Struct.new(:success?).new(true)]
    } do
      GTD::Mutation.stub :record, ->(**receipt) { receipts << receipt } do
        output, error = capture_io { assert_equal 0, GTD::ReadReview::CLI.new(argv).run }
        return [output, error, receipts]
      end
    end
  end

  def test_help_and_aliases_do_not_invoke_backend_or_record_mutations
    [[], ['help'], ['--help'], ['-h'], *%w[add list read update archive delete a save s].map { |command| [command, '--help'] }].each do |argv|
      stub_matter ->(*) { flunk 'Help contacted Matter' } do
        GTD::Mutation.stub :record, ->(**) { flunk 'Help recorded mutation' } do
          output = capture_io { assert_equal 0, GTD::ReadReview::CLI.new(argv).run }.first
          assert_includes output, 'gtd-read-review - Save read/review material'
          assert_includes output, 'delete ID'
        end
      end
    end
  end

  def test_add_aliases_save_queue_and_use_verified_id_for_canonical_receipt
    %w[add a save s].each do |command|
      calls = []
      response = lambda do |*args|
        calls << args
        expected = calls.one? ? ['matter', 'items', 'save', '--url', 'https://example.com/a?b=1&c=2', '--status', 'queue'] :
                                ['matter', 'items', 'get', 'itm_1']
        assert_equal expected, args
        [JSON.generate(item(url: 'https://example.com/a?b=1&c=2')), '', Struct.new(:success?).new(true)]
      end
      receipts = []
      stub_matter(response) do
        GTD::Mutation.stub :record, ->(**receipt) { receipts << receipt } do
          output, = capture_io do
            assert_equal 0, GTD::ReadReview::CLI.new([command, 'https://example.com/a?b=1&c=2', '--receipt-json']).run
          end
          assert_equal "Saved: itm_1  An article\n", output
        end
      end
      assert_equal 'itm_1', receipts.first[:resource_id]
      assert_equal 2, calls.size
    end

    response = lambda do |*args|
      expected = args[2] == 'save' ? %w[matter items save --url https://example.com --status queue] :
                                    %w[matter items get itm_1]
      assert_equal expected, args
      [JSON.generate(item(url: 'https://example.com')), '', Struct.new(:success?).new(true)]
    end
    stub_matter(response) do
      GTD::Mutation.stub :record, ->(**) {} do
        output = capture_io { GTD::ReadReview::CLI.new(%w[add https://example.com --json]).run }.first
        assert_equal item(url: 'https://example.com'), JSON.parse(output)
      end
    end
  end

  def test_add_returns_the_durable_canonical_item_when_matter_changes_the_id
    provisional = item(id: 'itm_provisional', url: 'https://x.com/person/status/123', processing_status: 'processing')
    canonical = item(id: 'itm_canonical', url: 'https://x.com/i/web/status/123')
    calls = []
    response = lambda do |*args|
      calls << args
      case args.drop(2)
      when ['save', '--url', 'https://x.com/person/status/123', '--status', 'queue']
        [JSON.generate(provisional), '', Struct.new(:success?).new(true)]
      when ['get', 'itm_provisional']
        ['', 'The requested resource was not found.', Struct.new(:success?).new(false)]
      when ['list', '--status', 'queue', '--order', 'updated', '--limit', '100']
        [JSON.generate({'results' => [canonical], 'has_more' => false}), '', Struct.new(:success?).new(true)]
      else
        flunk "Unexpected Matter call: #{args.inspect}"
      end
    end

    receipts = []
    stub_matter(response) do
      GTD::Mutation.stub :record, ->(**receipt) { receipts << receipt } do
        output, error = capture_io do
          assert_equal 0, GTD::ReadReview::CLI.new(%w[add https://x.com/person/status/123]).run
        end
        assert_equal "Saved: itm_canonical  An article\n", output
        assert_empty error
      end
    end

    assert_equal 'itm_canonical', receipts.first[:resource_id]
    assert_equal 3, calls.size
  end

  def test_add_does_not_report_or_record_success_when_the_item_never_appears
    provisional = item(id: 'itm_lost', url: 'https://example.com/lost', processing_status: 'processing')
    response = lambda do |*args|
      case args[2]
      when 'save'
        [JSON.generate(provisional), '', Struct.new(:success?).new(true)]
      when 'get'
        ['', 'The requested resource was not found.', Struct.new(:success?).new(false)]
      when 'list'
        [JSON.generate({'results' => [], 'has_more' => false}), '', Struct.new(:success?).new(true)]
      else
        flunk "Unexpected Matter call: #{args.inspect}"
      end
    end

    receipts = []
    cli = GTD::ReadReview::CLI.new(%w[add https://example.com/lost])
    stub_matter(response) do
      cli.stub :sleep, nil do
        GTD::Mutation.stub :record, ->(**receipt) { receipts << receipt } do
          error = assert_raises(GTD::ReadReview::Error) { capture_io { cli.run } }
          assert_includes error.message, 'write is uncertain'
        end
      end
    end
    assert_empty receipts
  end

  def test_add_propagates_verification_errors_other_than_not_found
    response = lambda do |*args|
      if args[2] == 'save'
        [JSON.generate(item(url: 'https://example.com')), '', Struct.new(:success?).new(true)]
      else
        ['', 'token expired', Struct.new(:success?).new(false)]
      end
    end

    stub_matter(response) do
      GTD::Mutation.stub :record, ->(**) { flunk 'Failure recorded mutation' } do
        error = assert_raises(GTD::ReadReview::Error) do
          GTD::ReadReview::CLI.new(%w[add https://example.com]).run
        end
        assert_includes error.message, 'token expired'
      end
    end
  end

  def test_list_defaults_to_queue_order_and_preserves_pagination
    page = {'results' => [item], 'has_more' => true, 'next_cursor' => 'next-page'}
    output, _, receipts = run_backend(['list'], %w[list --status queue --order library_position], page)
    assert_equal page, JSON.parse(output)
    assert_empty receipts
  end

  def test_list_exposes_filters_and_cursor_without_fetching_extra_pages
    argv = %w[list --status inbox --tag tag_1 --content-type pdf --updated-since 2026-09-06T09:00:00Z --limit 10 --cursor next-page --favorite]
    expected = %w[list --status inbox --order inbox_position --tag tag_1 --content-type pdf --updated-since 2026-09-06T09:00:00Z --limit 10 --cursor next-page --favorite]
    run_backend(argv, expected, {'results' => [], 'has_more' => false, 'next_cursor' => nil})
    run_backend(%w[list --status all --all --order updated --json], %w[list --status all --order updated --all],
                {'results' => [], 'has_more' => false})
    run_backend(%w[list --status archive], %w[list --status archive --order library_position], {'results' => [], 'has_more' => false})
  end

  def test_read_requests_full_markdown_without_backend_plain_and_never_receipts
    response = item(markdown: '# Title' + "\nLong content\n" * 100)
    output, error, receipts = run_backend(%w[read itm_1], %w[get itm_1 --include markdown], response)
    assert_equal response, JSON.parse(output)
    assert_empty error
    assert_empty receipts
  end

  def test_read_preserves_processing_missing_null_and_empty_content_distinctions
    [item(processing_status: 'processing', markdown: nil), item(processing_status: 'failed', markdown: nil),
     item(markdown: nil), item.reject { |key, _| key == 'markdown' }].each do |response|
      output, error, = run_backend(%w[read itm_1], %w[get itm_1 --include markdown], response)
      assert_equal response, JSON.parse(output)
      assert_includes error, 'unavailable or not ready'
    end
    output, error, = run_backend(%w[read itm_1], %w[get itm_1 --include markdown], item(markdown: ''))
    assert_equal '', JSON.parse(output)['markdown']
    assert_empty error
  end

  def test_update_archive_restore_and_delete_target_exact_ids_only
    _, _, receipts = run_backend(%w[update itm_1 --favorite false --progress 0 --status archive],
                                  %w[update itm_1 --status archive --favorite false --progress 0.0])
    assert_equal 'itm_1', receipts.first[:resource_id]
    run_backend(%w[update itm_1 --progress 1], %w[update itm_1 --progress 1.0])
    run_backend(%w[update itm_1 --status queue], %w[update itm_1 --status queue])
    output, = run_backend(%w[archive itm_1], %w[update itm_1 --status archive], item(status: 'archive'))
    assert_equal 0.25, JSON.parse(output)['reading_progress']
    _, _, receipts = run_backend(%w[delete itm_1 --receipt-json], %w[delete itm_1], {'ok' => true})
    assert_equal [{tool: 'read-review', action: 'delete', resource_type: 'item', resource_id: 'itm_1', print: true}], receipts
  end

  def test_invalid_arguments_fail_before_backend_or_receipt
    invalid = [['add'], %w[add file:///tmp/a.pdf], %w[add https:///missing-host], %w[add https://example.com extra],
               %w[add https://example.com --status archive], %w[list item], %w[list --status other], %w[list --order random],
               %w[list --limit 0], %w[list --limit 2x], %w[list --limit -1], %w[list --content-type text],
               %w[list --updated-since not-a-date], %w[list --tag ../bad], %w[list --all --cursor next],
               %w[read], %w[read itm_1 itm_2], %w[read ../itm_1], %w[read itm_1 --receipt-json],
               %w[update itm_1], %w[update itm_1 --status inbox], %w[update itm_1 --favorite perhaps],
               %w[update itm_1 --progress NaN], %w[update itm_1 --progress Infinity], %w[update itm_1 --progress 1.01],
               %w[update itm_1 --progress -0.1], %w[update itm_1 --progress 1oops],
               %w[update itm_1 --status queue --status archive], %w[update itm_1 --stat archive],
               %w[archive itm_1 --progress 1], %w[delete], %w[delete itm_1 itm_2], %w[delete itm_1 --all],
               %w[delete itm_1 --unknown], %w[update itm_1 --favorite]]
    stub_matter ->(*) { flunk 'Invalid arguments contacted Matter' } do
      GTD::Mutation.stub :record, ->(**) { flunk 'Invalid arguments recorded success' } do
        invalid.each do |argv|
          assert_raises(GTD::ReadReview::Error, argv.inspect) { GTD::ReadReview::CLI.new(argv).run }
        end
      end
    end
  end

  def test_backend_failures_and_unexpected_results_do_not_record_success
    [['', 'authentication failed', false], ['not json', '', true], ['{}', '', true],
     [JSON.generate(item(id: 'different')), '', true], ['null', '', true]].each do |output, error, success|
      stub_matter [output, error, Struct.new(:success?).new(success)] do
        GTD::Mutation.stub :record, ->(**) { flunk 'Failure recorded mutation' } do
          assert_raises(GTD::ReadReview::Error) { GTD::ReadReview::CLI.new(%w[update itm_1 --status archive]).run }
        end
      end
    end
    stub_matter ->(*) { raise Errno::ENOENT } do
      assert_match /mise install/, assert_raises(GTD::ReadReview::Error) { GTD::ReadReview::CLI.new(['list']).run }.message
    end
  end

  def test_incomplete_pagination_and_unsuccessful_delete_are_not_success
    [[['list'], {'results' => [item], 'has_more' => true}],
     [['list'], {'results' => [{'title' => 'No ID'}], 'has_more' => false}],
     [%w[delete itm_1], {'ok' => false}]].each do |argv, response|
      stub_matter [JSON.generate(response), '', Struct.new(:success?).new(true)] do
        GTD::Mutation.stub :record, ->(**) { flunk 'Invalid result recorded success' } do
          assert_raises(GTD::ReadReview::Error) { GTD::ReadReview::CLI.new(argv).run }
        end
      end
    end
  end

  def test_unknown_command_raises_error
    assert_raises(GTD::ReadReview::UnknownCommand) { GTD::ReadReview::CLI.new(['unknown']).run }
  end
end
