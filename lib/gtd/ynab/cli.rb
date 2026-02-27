require_relative 'errors'
require_relative 'api_client'
require_relative 'transaction_file'
require_relative 'categorizer'
require_relative 'session_log'
require_relative 'formatters'

module GTD
  module YNAB
    class CLI
      HELP_TEXT = <<~HELP
        gtd-ynab - YNAB transaction categorization pipeline

        Commands:
          fetch [--output FILE]               Fetch unapproved transactions
          categorize TXN_ID CATEGORY_ID       Record category decision
          approve TXN_ID                      Approve using current YNAB category
          skip TXN_ID                         Skip transaction
          review --file FILE                  Show pending/processed summary
          submit --file FILE                  Submit categorized decisions to YNAB
          log --file FILE                     Write session log

        Defaults:
          fetch output: tmp/ynab-transactions.json
          decision file: tmp/ynab-suggested.json
      HELP

      def initialize(argv)
        @command = argv[0]
        @args = argv[1..]
      end

      def run
        case @command
        when 'fetch' then fetch
        when 'categorize' then categorize
        when 'approve' then approve
        when 'skip' then skip
        when 'review' then review
        when 'submit' then submit
        when 'log' then log
        when 'help', '-h', '--help', nil
          puts HELP_TEXT
          0
        else
          raise UnknownCommand, @command
        end
      end

      private

      def fetch
        output = option('--output') || 'tmp/ynab-transactions.json'
        transactions = ApiClient.new.fetch_unapproved_transactions
        TransactionFile.new(output).write(transactions)
        warn "Fetched #{transactions.length} transactions"
        0
      end

      def categorize
        transaction_id = @args[0] || raise(ArgumentError, 'transaction ID required')
        category_id = @args[1] || raise(ArgumentError, 'category ID required')

        with_transactions do |transactions, file|
          Categorizer.new(transactions).categorize(transaction_id, category_id)
          file.write(transactions)
        end

        puts "Categorized #{transaction_id} -> #{category_id}"
        0
      end

      def approve
        transaction_id = @args[0] || raise(ArgumentError, 'transaction ID required')

        with_transactions do |transactions, file|
          Categorizer.new(transactions).approve(transaction_id)
          file.write(transactions)
        end

        puts "Approved #{transaction_id}"
        0
      end

      def skip
        transaction_id = @args[0] || raise(ArgumentError, 'transaction ID required')

        with_transactions do |transactions, file|
          Categorizer.new(transactions).skip(transaction_id)
          file.write(transactions)
        end

        puts "Skipped #{transaction_id}"
        0
      end

      def review
        with_transactions do |transactions, _file|
          categorizer = Categorizer.new(transactions)
          summary = categorizer.summary
          puts "Processed: #{summary[:processed]} / #{summary[:total]}"
          puts "Categorized: #{summary[:categorized]} | Approved-only: #{summary[:approved_only]} | Skipped: #{summary[:skipped]}"
          puts ''
          puts 'Pending:'
          categorizer.pending.each do |transaction|
            puts "#{transaction['id']} | #{transaction['date']} | #{transaction['payee_name']} | #{Formatters.amount(transaction['amount'])}"
          end
        end
        0
      end

      def submit
        updates = nil
        with_transactions do |transactions, _file|
          updates = Categorizer.new(transactions).updates_for_submit
        end

        ApiClient.new.submit_updates(updates)
        puts "Submitted #{updates.length} updates"
        0
      end

      def log
        path = nil
        with_transactions do |transactions, _file|
          path = SessionLog.new.write(transactions)
        end

        puts path
        0
      end

      def with_transactions
        file = TransactionFile.new(option('--file') || 'tmp/ynab-suggested.json')
        transactions = file.read
        yield(transactions, file)
      end

      def option(name)
        index = @args.index(name)
        return nil unless index

        @args[index + 1]
      end
    end
  end
end
