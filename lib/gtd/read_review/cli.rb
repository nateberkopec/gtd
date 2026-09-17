require 'date'
require 'json'
require 'tempfile'
require 'optparse'
require 'uri'
require_relative '../mutation'

module GTD
  module ReadReview
    class Error < StandardError; end
    class ItemNotFound < Error; end
    class MissingURL < Error; end
    class UnknownCommand < Error; end

    class CLI
      ALIASES = {'a' => 'add', 'save' => 'add', 's' => 'add'}.freeze
      MUTATIONS = %w[add update archive delete].freeze
      COMMANDS = %w[list read add update archive delete].freeze
      ID_PATTERN = /\A[A-Za-z0-9_-]+\z/
      VERIFICATION_DELAYS = [0, 1, 2, 4, 8, 15, 30].freeze
      TRACKING_QUERY_KEYS = %w[fbclid gclid ref_src].freeze
      HELP_TEXT = <<~HELP
        gtd-read-review - Save read/review material to Matter and manage its queue

        Commands:
          add URL           Save an HTTP(S) URL to the queue (aliases: a, save, s)
          list              List queue items in reading-list order
            --status VALUE    inbox, queue (default), archive, all
            --order VALUE     library_position, inbox_position, updated
            --tag ID          Filter by tag ID
            --content-type T  article, podcast, video, pdf, tweet, newsletter
            --favorite        Only favorites
            --updated-since ISO  Filter by modification date/time
            --limit N         Positive page size
            --cursor CURSOR   Next page cursor (from previous result)
            --all             Fetch all pages (cannot combine with --cursor)
          read ID           Read item metadata and full markdown content
          update ID         Change only supplied fields (at least one required)
            --status VALUE    queue or archive
            --favorite BOOL   true or false
            --progress N      Reading progress from 0 to 1
          archive ID        Set status to archive; leave reading progress unchanged
          delete ID         Delete exactly one item

        list/read/update/archive/delete return JSON, including IDs and pagination.
        add verifies durable queue presence for up to 60 seconds, then prints the
        canonical saved ID/title; --json returns the complete verified item.
        All commands accept --json and --help. Mutations accept --receipt-json
        to append a JSON receipt after their output. Reads never write receipts.
        Restore an archived item with: update ID --status queue
        read preserves processing_status and missing/null/empty markdown distinctly.
        Matter accepts HTTP(S) URLs, not local files. Use exact IDs from list/read.
      HELP

      def initialize(argv)
        @args = argv.dup
        @command = @args.shift
        @command = ALIASES.fetch(@command, @command)
        @options = {}
      end

      def run
        if [nil, 'help', '-h', '--help'].include?(@command)
          puts HELP_TEXT
          return 0
        end
        raise UnknownCommand, @command unless COMMANDS.include?(@command)

        parse_options
        if @options[:help]
          puts HELP_TEXT
          return 0
        end
        backend_args = arguments
        result = call_matter(*backend_args)
        validate_result!(result)
        result = verify_added_item!(result) if @command == 'add'
        if @command == 'read' && (result['processing_status'] != 'completed' || result['markdown'].nil?)
          warn "Matter content unavailable or not ready (processing_status: #{result['processing_status'].inspect}); inspect metadata before retrying"
        end
        if @command == 'add' && !@options[:json]
          puts "Saved: #{result['id']}  #{result['title']}"
        else
          puts JSON.pretty_generate(result)
        end
        if MUTATIONS.include?(@command)
          GTD::Mutation.record(tool: 'read-review', action: @command, resource_type: 'item',
                               resource_id: @command == 'delete' ? @args.first : result['id'],
                               print: @options[:receipt_json])
        end
        0
      end

      private

      def option(parser, flag, key)
        parser.on(flag) do |value|
          raise Error, "duplicate option --#{key.to_s.tr('_', '-')}" if @options.key?(key)
          @options[key] = value
        end
      end

      def parse_options
        parser = OptionParser.new
        parser.require_exact = true
        option(parser, '--help', :help)
        parser.on('-h') { @options[:help] = true }
        option(parser, '--json', :json)
        option(parser, '--receipt-json', :receipt_json) if MUTATIONS.include?(@command)
        if @command == 'list'
          %w[status order tag content-type updated-since limit cursor].each do |name|
            option(parser, "--#{name} VALUE", name.tr('-', '_').to_sym)
          end
          option(parser, '--favorite', :favorite)
          option(parser, '--all', :all)
        elsif @command == 'update'
          %w[status favorite progress].each { |name| option(parser, "--#{name} VALUE", name.to_sym) }
        end
        parser.parse!(@args)
      rescue OptionParser::ParseError => e
        raise Error, e.message
      end

      def arguments
        expected = @command == 'list' ? 0 : 1
        raise MissingURL if @command == 'add' && @args.empty?
        raise Error, "#{@command} requires #{expected.zero? ? 'no positional arguments' : 'exactly one ' + (@command == 'add' ? 'URL' : 'item ID')}" unless @args.size == expected

        case @command
        when 'list' then list_arguments
        when 'add'
          uri = URI.parse(@args.first)
          raise Error, 'add requires an HTTP(S) URL with a host, not a local file' unless %w[http https].include?(uri.scheme) && !uri.host.to_s.empty?
          ['save', '--url', @args.first, '--status', 'queue']
        else
          validate_id!(@args.first)
          case @command
          when 'read' then ['get', @args.first, '--include', 'markdown']
          when 'archive' then ['update', @args.first, '--status', 'archive']
          when 'delete' then ['delete', @args.first]
          when 'update' then update_arguments
          end
        end
      rescue URI::InvalidURIError
        raise Error, 'add requires a valid HTTP(S) URL'
      end

      def validate_id!(id)
        raise Error, 'ID must contain only letters, digits, underscores, or hyphens' unless id&.match?(ID_PATTERN)
      end

      def enum!(key, allowed)
        value = @options[key]
        raise Error, "--#{key.to_s.tr('_', '-')} must be #{allowed.join(', ')}" if value && !allowed.include?(value)
      end

      def list_arguments
        @options[:status] ||= 'queue'
        @options[:order] ||= case @options[:status]
                            when 'inbox' then 'inbox_position'
                            when 'all' then 'updated'
                            else 'library_position'
                            end
        enum!(:status, %w[inbox queue archive all])
        enum!(:order, %w[library_position inbox_position updated])
        enum!(:content_type, %w[article podcast video pdf tweet newsletter])
        validate_id!(@options[:tag]) if @options[:tag]
        if @options[:limit] && !@options[:limit].match?(/\A[1-9]\d*\z/)
          raise Error, '--limit must be a positive integer'
        end
        raise Error, '--cursor cannot be empty' if @options[:cursor]&.empty?
        raise Error, 'use either --all or --cursor' if @options[:all] && @options[:cursor]
        if @options[:updated_since]
          value = @options[:updated_since]
          value.match?(/\A\d{4}-\d{2}-\d{2}\z/) ? Date.iso8601(value) : DateTime.iso8601(value)
        end
        args = ['list']
        %i[status order tag content_type updated_since limit cursor].each do |key|
          args.concat(["--#{key.to_s.tr('_', '-')}", @options[key]]) if @options[key]
        end
        args << '--favorite' if @options[:favorite]
        args << '--all' if @options[:all]
        args
      rescue ArgumentError
        raise Error, '--updated-since must be an ISO date or timestamp'
      end

      def update_arguments
        enum!(:status, %w[queue archive])
        enum!(:favorite, %w[true false])
        if @options[:progress]
          number = Float(@options[:progress], exception: false)
          raise Error, '--progress must be a finite number from 0 to 1' unless number&.finite? && number.between?(0, 1)
          @options[:progress] = number.to_s
        end
        keys = %i[status favorite progress].select { |key| @options.key?(key) }
        raise Error, 'update requires --status, --favorite, or --progress' if keys.empty?
        ['update', @args.first, *keys.flat_map { |key| ["--#{key}", @options[key]] }]
      end

      def verify_added_item!(accepted)
        target_identities = [@args.first, accepted['url']].compact.map { |url| url_identity(url) }.uniq
        VERIFICATION_DELAYS.each do |delay|
          sleep(delay) if delay.positive?
          durable = durable_item_by_id(accepted['id'])
          return durable if durable
          canonical = recent_queue_items.find do |item|
            item['url'] && target_identities.include?(url_identity(item['url']))
          end
          return canonical if canonical
        end
        raise Error, "Matter accepted the request as #{accepted['id']}, but the URL was not found in the library after 60 seconds; the write is uncertain and must not be retried without approval"
      end

      def durable_item_by_id(id)
        result = call_matter('get', id)
        valid_item!(result)
        result
      rescue ItemNotFound
        nil
      end

      def recent_queue_items
        result = call_matter('list', '--status', 'queue', '--order', 'updated', '--limit', '100')
        valid = result.is_a?(Hash) && result['results'].is_a?(Array) && [true, false].include?(result['has_more'])
        valid &&= result['results'].all? { |item| valid_item?(item) }
        raise Error, 'Matter returned an unexpected result while verifying the save' unless valid
        result['results']
      end

      def url_identity(value)
        uri = URI.parse(value)
        host = uri.host.to_s.downcase.sub(/\Awww\./, '')
        if %w[x.com twitter.com].include?(host) && (match = uri.path.match(%r{/status/(\d+)}))
          return "x-status:#{match[1]}"
        end
        query = URI.decode_www_form(uri.query.to_s).reject do |key, _|
          key.start_with?('utm_') || TRACKING_QUERY_KEYS.include?(key)
        end.sort
        path = uri.path.empty? ? '/' : uri.path
        path = path.delete_suffix('/') unless path == '/'
        [host, path, URI.encode_www_form(query)].join('|')
      rescue URI::InvalidURIError
        value
      end

      def valid_item?(result)
        result.is_a?(Hash) && result['id'].is_a?(String) && result['id'].match?(ID_PATTERN)
      end

      def valid_item!(result)
        raise Error, 'Matter returned an unexpected item while verifying the save' unless valid_item?(result)
      end

      def call_matter(*args)
        # Matter's compiled CLI can truncate large stdout writes to a pipe.
        Tempfile.create('gtd-matter-output') do |output|
          Tempfile.create('gtd-matter-error') do |error|
            pid = Process.spawn('matter', 'items', *args, out: output, err: error)
            _, status = Process.wait2(pid)
            error.rewind
            unless status.success?
              message = error.read.strip
              raise ItemNotFound, "Matter failed: #{message}" if message.match?(/(?:resource was|item) not found/i)
              raise Error, "Matter failed: #{message}"
            end
            output.rewind
            JSON.parse(output.read)
          end
        end
      rescue JSON::ParserError
        raise Error, 'Matter returned invalid JSON; verify the item before retrying a mutation'
      rescue Errno::ENOENT
        raise Error, 'matter is missing; run mise install'
      end

      def validate_result!(result)
        valid = result.is_a?(Hash)
        if @command == 'list'
          valid &&= result['results'].is_a?(Array) && [true, false].include?(result['has_more'])
          valid &&= !result['next_cursor'].to_s.empty? if valid && result['has_more']
          valid &&= result['results'].all? { |item| item.is_a?(Hash) && item['id'].is_a?(String) && item['id'].match?(ID_PATTERN) } if valid
        elsif @command == 'delete'
          valid &&= result['ok'] == true
        else
          valid &&= result['id'].is_a?(String) && result['id'].match?(ID_PATTERN)
          valid &&= result['id'] == @args.first unless @command == 'add'
        end
        raise Error, 'Matter returned an unexpected result; verify the item before retrying a mutation' unless valid
      end
    end
  end
end
