module GTD
  module YNAB
    class TransactionModel
      attr_reader :index

      def initialize(transactions)
        @transactions = transactions
        @index = 0
      end

      def current
        @transactions[@index]
      end

      def total
        @transactions.length
      end

      def next!
        @index += 1
      end

      def done?
        @index >= total
      end

      def position
        @index + 1
      end
    end
  end
end
