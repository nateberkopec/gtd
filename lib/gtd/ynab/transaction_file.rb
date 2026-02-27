require 'json'
require 'fileutils'

module GTD
  module YNAB
    class TransactionFile
      def initialize(path)
        @path = path
      end

      def read
        return [] unless File.exist?(@path)

        data = JSON.parse(File.read(@path))
        raise Error, 'Transaction file must contain a JSON array' unless data.is_a?(Array)

        data
      rescue JSON::ParserError => e
        raise Error, "Invalid JSON in #{@path}: #{e.message}"
      end

      def write(transactions)
        raise Error, 'Transactions must be an array' unless transactions.is_a?(Array)

        FileUtils.mkdir_p(File.dirname(@path))
        File.write(@path, JSON.pretty_generate(transactions))
      end
    end
  end
end
