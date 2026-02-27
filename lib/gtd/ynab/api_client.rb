require_relative 'errors'

module GTD
  module YNAB
    class ApiClient
      DEFAULT_BUDGET_ID = 'last-used'.freeze

      def initialize(token: ENV['YNAB_TOKEN'], budget_id: DEFAULT_BUDGET_ID, api: nil)
        @token = token
        @budget_id = budget_id
        @api = api
        validate_token!
      end

      def fetch_unapproved_transactions
        categories = category_lookup
        accounts = account_lookup
        payees = payee_lookup

        response = api.transactions.get_transactions(@budget_id, type: 'unapproved')
        response.data.transactions.map do |transaction|
          {
            'id' => transaction.id,
            'date' => transaction.date.to_s,
            'payee_name' => payees[transaction.payee_id] || transaction.import_payee_name || 'Unknown',
            'amount' => transaction.amount,
            'account_name' => accounts[transaction.account_id] || transaction.account_id,
            'ynab_category' => categories[transaction.category_id] || 'Uncategorized',
            'ynab_category_id' => transaction.category_id,
            'approved' => transaction.approved
          }
        end
      end

      def submit_updates(updates)
        return if updates.empty?

        api.transactions.update_transactions(@budget_id, { transactions: updates })
      end

      def categories
        @categories ||= api.categories.get_categories(@budget_id).data.category_groups.flat_map do |group|
          group.categories.map { |category| { 'id' => category.id, 'name' => category.name } }
        end
      end

      def find_category_by_name(name)
        needle = name.to_s.strip.downcase
        return nil if needle.empty?

        categories.find { |category| category['name'].downcase == needle } ||
          categories.find { |category| category['name'].downcase.include?(needle) }
      end

      private

      def validate_token!
        return unless @api.nil?
        return if @token && !@token.strip.empty?

        raise Error, 'YNAB_TOKEN is required'
      end

      def api
        return @api if @api

        require 'logger'
        require 'ynab'
        @api = ::YNAB::API.new(@token)
      rescue LoadError => e
        raise Error, "Failed to load YNAB client dependencies: #{e.message}"
      end

      def account_lookup
        api.accounts.get_accounts(@budget_id).data.accounts.each_with_object({}) do |account, lookup|
          lookup[account.id] = account.name
        end
      end

      def payee_lookup
        api.payees.get_payees(@budget_id).data.payees.each_with_object({}) do |payee, lookup|
          lookup[payee.id] = payee.name
        end
      end

      def category_lookup
        categories.each_with_object({}) { |category, lookup| lookup[category['id']] = category['name'] }
      end
    end
  end
end
