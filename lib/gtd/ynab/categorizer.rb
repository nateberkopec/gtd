module GTD
  module YNAB
    class Categorizer
      def initialize(transactions)
        @transactions = transactions
      end

      def categorize(transaction_id, category_id, category_name: nil, source: nil)
        transaction = find_transaction(transaction_id)
        suggestion = matching_suggestion(transaction, category_id)
        transaction['decision'] = {
          'action' => 'categorize',
          'category_id' => category_id,
          'category' => category_name || suggestion&.dig('category'),
          'source' => source || suggestion&.dig('label') || 'manual'
        }
      end

      def approve(transaction_id)
        transaction = find_transaction(transaction_id)
        transaction['decision'] = {
          'action' => 'approve',
          'category_id' => transaction['ynab_category_id'],
          'category' => transaction['ynab_category'],
          'source' => 'ynab'
        }
      end

      def skip(transaction_id)
        transaction = find_transaction(transaction_id)
        transaction['decision'] = { 'action' => 'skip' }
      end

      def pending
        @transactions.select { |transaction| transaction['decision'].nil? }
      end

      def updates_for_submit
        @transactions.filter_map do |transaction|
          decision = transaction['decision']
          next unless %w[categorize approve].include?(decision&.dig('action'))

          payload = { 'id' => transaction['id'], 'approved' => true }
          category_id = decision['category_id']
          payload['category_id'] = category_id if category_id
          payload
        end
      end

      def summary
        decisions = @transactions.map { |transaction| transaction['decision'] }.compact
        categorized = decisions.count { |decision| decision['action'] == 'categorize' }
        approved = decisions.count { |decision| decision['action'] == 'approve' }
        skipped = decisions.count { |decision| decision['action'] == 'skip' }

        {
          processed: decisions.length,
          categorized: categorized,
          approved_only: approved,
          skipped: skipped,
          pending: @transactions.length - decisions.length,
          total: @transactions.length
        }
      end

      private

      def find_transaction(transaction_id)
        @transactions.find { |transaction| transaction['id'] == transaction_id } ||
          raise(ArgumentError, "Transaction not found: #{transaction_id}")
      end

      def matching_suggestion(transaction, category_id)
        transaction.fetch('suggestions', []).find { |suggestion| suggestion['category_id'] == category_id }
      end
    end
  end
end
