require_relative 'errors'
require_relative 'api_client'
require_relative 'transaction_file'
require_relative 'categorizer'
require_relative 'transaction_view'
require_relative 'summary_view'
require_relative 'transaction_model'
require_relative 'summary_model'
require_relative 'session_log'

module GTD
  module YNAB
    class TUI
      def initialize(file_path, api_client: nil)
        @file_path = file_path
        @transaction_file = TransactionFile.new(file_path)
        @api_client = api_client
      end

      def run
        transactions = @transaction_file.read
        categorizer = Categorizer.new(transactions)
        model = TransactionModel.new(transactions)
        view = TransactionView.new

        until model.done?
          transaction = model.current
          puts
          puts view.render(transaction, index: model.position, total: model.total)
          print '> '
          choice = $stdin.gets&.strip&.downcase
          break if choice == 'q'

          handle_choice(choice, transaction, categorizer)
          @transaction_file.write(transactions)
          model.next!
        end

        summary = categorizer.summary
        puts
        puts SummaryView.new.render(summary)
        print '> '
        confirmed = SummaryModel.new.confirm?($stdin.gets)

        if confirmed
          updates = categorizer.updates_for_submit
          api_client.submit_updates(updates)
          puts "Submitted #{updates.length} updates"
        else
          puts 'Submission skipped.'
        end

        log_path = SessionLog.new.write(transactions)
        puts "Session log: #{log_path}"
        0
      end

      private

      def handle_choice(choice, transaction, categorizer)
        case choice
        when 'y' then categorizer.approve(transaction['id'])
        when 'c' then apply_suggestion(transaction, 'claude', categorizer)
        when '1' then apply_suggestion(transaction, 'alt1', categorizer)
        when '2' then apply_suggestion(transaction, 'alt2', categorizer)
        when '3' then apply_suggestion(transaction, 'alt3', categorizer)
        when 't' then apply_custom(transaction, categorizer)
        else categorizer.skip(transaction['id'])
        end
      end

      def apply_suggestion(transaction, label, categorizer)
        suggestion = transaction.fetch('suggestions', []).find { |item| item['label'] == label }
        return categorizer.skip(transaction['id']) unless suggestion&.dig('category_id')

        categorizer.categorize(
          transaction['id'],
          suggestion['category_id'],
          category_name: suggestion['category'],
          source: label
        )
      end

      def apply_custom(transaction, categorizer)
        print 'Category name: '
        name = $stdin.gets&.strip
        category = api_client.find_category_by_name(name)

        unless category
          warn "Could not match category: #{name}"
          return categorizer.skip(transaction['id'])
        end

        categorizer.categorize(
          transaction['id'],
          category['id'],
          category_name: category['name'],
          source: 'custom'
        )
      end

      def api_client
        @api_client ||= ApiClient.new
      end
    end
  end
end
