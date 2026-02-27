require 'fileutils'
require 'time'
require_relative 'formatters'
require_relative 'categorizer'

module GTD
  module YNAB
    class SessionLog
      def initialize(log_dir: 'logs')
        @log_dir = log_dir
      end

      def write(transactions, at: Time.now)
        FileUtils.mkdir_p(@log_dir)
        path = File.join(@log_dir, "ynab-#{at.strftime('%Y-%m-%d-%H%M%S')}.log")
        File.write(path, render(transactions, at))
        path
      end

      def render(transactions, at)
        summary = Categorizer.new(transactions).summary
        lines = []
        lines << '# YNAB Categorization Session'
        lines << "# Date: #{at.strftime('%Y-%m-%d %H:%M:%S')}"
        lines << "# Processed: #{summary[:processed]} | Categorized: #{summary[:categorized]} | Approved-only: #{summary[:approved_only]} | Skipped: #{summary[:skipped]}"
        lines << ''
        lines << '## Decisions'
        lines.concat(decision_lines(transactions))
        lines << ''
        lines << '## Skipped'
        lines.concat(skipped_lines(transactions))
        lines << ''
        lines << '## Potential New Rules'
        lines.concat(rule_lines(transactions))
        lines.join("\n") + "\n"
      end

      private

      def decision_lines(transactions)
        transactions.filter_map do |transaction|
          decision = transaction['decision']
          next unless %w[categorize approve].include?(decision&.dig('action'))

          format_decision_line(transaction, decision)
        end
      end

      def skipped_lines(transactions)
        transactions.filter_map do |transaction|
          next unless transaction.dig('decision', 'action') == 'skip'

          "#{transaction['date']} | #{transaction['payee_name']} | #{Formatters.amount(transaction['amount'])} | #{transaction['account_name']} | SKIPPED"
        end
      end

      def rule_lines(transactions)
        transactions.filter_map do |transaction|
          decision = transaction['decision']
          next unless decision&.dig('action') == 'categorize'
          next unless decision['category']

          "#{transaction['payee_name']} on #{transaction['account_name']} → #{decision['category']}"
        end.uniq
      end

      def format_decision_line(transaction, decision)
        if decision['action'] == 'approve'
          "#{transaction['date']} | #{transaction['payee_name']} | #{Formatters.amount(transaction['amount'])} | #{transaction['account_name']} | APPROVED (ynab: #{transaction['ynab_category']})"
        else
          source = decision['source'] || 'manual'
          category = decision['category'] || decision['category_id']
          "#{transaction['date']} | #{transaction['payee_name']} | #{Formatters.amount(transaction['amount'])} | #{transaction['account_name']} | → #{category} (#{source})"
        end
      end
    end
  end
end
