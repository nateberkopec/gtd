require 'json'
require 'open3'
require_relative '../mutation'

module GTD
  module Email
    class Error < StandardError; end
    class MissingArgument < Error; end
    class UnknownCommand < Error; end

    class CLI
      MUTATIONS = %w[archive a blackhole delete d move m draft].freeze
      BLACKHOLE_FOLDER = '+SaneBlackHole'.freeze
      BRIEF_LINE_LIMIT = 40
      BRIEF_LINE_WIDTH = 200

      HELP_TEXT = <<~HELP
        gtd-email - Email CLI wrapper (himalaya)

        Commands:
          list [--folder FOLDER]  List emails (default: INBOX)
          read ID [--folder F]    Read email content
            --brief                 Drop blank lines and stop after #{BRIEF_LINE_LIMIT} lines
          archive ID [--folder F] Archive email (move to Archive)
          blackhole ID [--folder F]  Move email to #{BLACKHOLE_FOLDER} (sender never needs action)
          delete ID [--folder F]  Delete email
          move ID DEST [--folder F]  Move email to folder DEST
          folders                 List available folders
          search QUERY            Search emails
          draft TO SUBJECT BODY   Save a draft email

        The --folder flag selects the source folder (default: INBOX)
        for read/archive/blackhole/delete/move. e.g. `archive 12 --folder +SaneNews`

        Configuration:
          GTD_EMAIL_FROM is required for drafts; GTD_EMAIL_DRAFTS_FOLDER defaults to Drafts.
          Run 'himalaya' for interactive setup
          Config: ~/.config/himalaya/config.toml
      HELP

      def initialize(argv)
        argv = argv.dup
        @receipt_json = !!argv.delete('--receipt-json')
        @command = argv[0]
        @args = argv[1..]
      end

      def run
        result = dispatch
        GTD::Mutation.record(tool: 'email', action: @command, resource_type: 'message',
                             resource_id: @mutation_resource_id || @args.first,
                             print: @receipt_json) if result.zero? && MUTATIONS.include?(@command)
        result
      end

      def dispatch
        case @command
        when 'list', 'l'
          list_emails
        when 'read', 'r'
          read_email
        when 'archive', 'a'
          archive_email
        when 'blackhole'
          blackhole_email
        when 'delete', 'd'
          delete_email
        when 'move', 'm'
          move_email
        when 'folders'
          list_folders
        when 'search', 's'
          search_emails
        when 'draft'
          draft_email
        when 'help', '-h', '--help', nil
          puts HELP_TEXT
          0
        else
          raise UnknownCommand, @command
        end
      end

      private

      def list_emails
        system('himalaya', 'envelope', 'list', *@args, err: File::NULL)
        $?.success? ? 0 : 1
      end

      def read_email
        raise MissingArgument, 'read requires an email ID' if @args.empty?
        args, opts = extract_folder(@args)
        brief = args.delete('--brief')
        raise MissingArgument, 'read requires an email ID' if args.empty?

        unless brief
          system('himalaya', 'message', 'read', *opts, *args)
          return $?.success? ? 0 : 1
        end

        output, status = Open3.capture2('himalaya', 'message', 'read', *opts, *args)
        return 1 unless status.success?

        puts brief_message(output)
        0
      end

      def brief_message(text)
        lines = text.lines.map { |line| line.rstrip[0, BRIEF_LINE_WIDTH] }.reject(&:empty?)
        kept = lines.first(BRIEF_LINE_LIMIT)
        omitted = lines.size - kept.size
        kept << "[... #{omitted} more lines; run read without --brief for the full message]" if omitted.positive?
        kept.join("\n")
      end

      def archive_email
        raise MissingArgument, 'archive requires an email ID' if @args.empty?
        args, opts = extract_folder(@args)
        raise MissingArgument, 'archive requires an email ID' if args.empty?
        system('himalaya', 'message', 'move', *opts, 'Archive', *args, err: File::NULL)
        $?.success? ? 0 : 1
      end

      def blackhole_email
        raise MissingArgument, 'blackhole requires an email ID' if @args.empty?
        args, opts = extract_folder(@args)
        raise MissingArgument, 'blackhole requires an email ID' if args.empty?
        system('himalaya', 'message', 'move', *opts, BLACKHOLE_FOLDER, *args, err: File::NULL)
        $?.success? ? 0 : 1
      end

      def delete_email
        raise MissingArgument, 'delete requires an email ID' if @args.empty?
        args, opts = extract_folder(@args)
        raise MissingArgument, 'delete requires an email ID' if args.empty?
        system('himalaya', 'message', 'delete', *opts, *args, err: File::NULL)
        $?.success? ? 0 : 1
      end

      def move_email
        raise MissingArgument, 'move requires ID and FOLDER' if @args.size < 2
        args, opts = extract_folder(@args)
        raise MissingArgument, 'move requires ID and FOLDER' if args.size < 2
        id = args[0]
        dest = args[1]
        system('himalaya', 'message', 'move', *opts, dest, id, err: File::NULL)
        $?.success? ? 0 : 1
      end

      # Pull a --folder VALUE pair out of args, returning the remaining
      # positional args and an opts array suitable for himalaya.
      def extract_folder(args)
        folder = nil
        remaining = []
        i = 0
        while i < args.length
          if args[i] == '--folder' && args[i + 1]
            folder = args[i + 1]
            i += 2
          elsif args[i].to_s.start_with?('--folder=')
            folder = args[i].sub(/^--folder=/, '')
            i += 1
          else
            remaining << args[i]
            i += 1
          end
        end
        opts = folder ? ['--folder', folder] : []
        [remaining, opts]
      end

      def list_folders
        system('himalaya', 'folder', 'list', err: File::NULL)
        $?.success? ? 0 : 1
      end

      def search_emails
        raise MissingArgument, 'search requires a query' if @args.empty?
        system('himalaya', 'envelope', 'list', *@args, err: File::NULL)
        $?.success? ? 0 : 1
      end

      def draft_email
        raise MissingArgument, 'draft requires TO, SUBJECT, and BODY' if @args.size < 3
        from = ENV['GTD_EMAIL_FROM']
        raise MissingArgument, 'GTD_EMAIL_FROM is required for drafts' if from.to_s.empty?
        to, subject = @args.first(2)
        raise Error, 'email headers cannot contain newlines' if [from, to, subject].any? { |value| value.match?(/[\r\n]/) }

        folder = ENV.fetch('GTD_EMAIL_DRAFTS_FOLDER', 'Drafts')
        body = @args[2..].join(' ')
        html = body.split("\n").map { |line| "<div>#{line.empty? ? '<br>' : escape_html(line)}</div>" }.join
        message = "From: #{from}\r\nTo: #{to}\r\nSubject: #{subject}\r\nContent-Type: text/html; charset=UTF-8\r\nMIME-Version: 1.0\r\n\r\n#{html}\r\n"
        output, error, status = Open3.capture3('himalaya', 'message', 'save', '--folder', folder, '--output', 'json', message)
        raise Error, "himalaya save failed: #{error.strip}" unless status.success?
        saved = JSON.parse(output)
        saved = saved.first if saved.is_a?(Array)
        id = saved['id'] if saved.is_a?(Hash)
        raise Error, 'himalaya save did not return a stable draft ID' if id.to_s.empty?
        @mutation_resource_id = id

        system('himalaya', 'flag', 'add', '--folder', folder, id.to_s, 'draft') ? 0 : 1
      rescue JSON::ParserError
        raise Error, 'himalaya save returned invalid JSON'
      end

      def escape_html(text)
        text.gsub('&', '&amp;').gsub('<', '&lt;').gsub('>', '&gt;')
      end
    end
  end
end
