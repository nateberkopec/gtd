require_relative 'formatters'

module GTD
  module YNAB
    class TransactionView
      def render(transaction, index:, total:)
        suggestions = suggestion_lines(transaction)

        [
          "Transaction #{index}/#{total}",
          "Date:    #{transaction['date']}",
          "Payee:   #{transaction['payee_name']}",
          "Amount:  #{Formatters.amount(transaction['amount'])}",
          "Account: #{transaction['account_name']}",
          '',
          *suggestions,
          '',
          '[t] type custom   [s] skip   [q] done'
        ].join("\n")
      end

      private

      def suggestion_lines(transaction)
        suggestions = transaction.fetch('suggestions', [])
        lookup = suggestions.each_with_object({}) { |suggestion, memo| memo[suggestion['label']] = suggestion }

        [
          "[y] YNAB:    #{lookup.dig('ynab', 'category') || transaction['ynab_category'] || '—'}",
          "[c] Claude:  #{lookup.dig('claude', 'category') || '—'}",
          "[1]          #{lookup.dig('alt1', 'category') || '—'}",
          "[2]          #{lookup.dig('alt2', 'category') || '—'}",
          "[3]          #{lookup.dig('alt3', 'category') || '—'}"
        ]
      end
    end
  end
end
