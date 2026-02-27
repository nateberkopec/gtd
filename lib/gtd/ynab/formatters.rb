module GTD
  module YNAB
    module Formatters
      module_function

      def amount(milliunits)
        value = milliunits.to_i / 1000.0
        sign = value.negative? ? '-' : ''
        "#{sign}$#{format('%.2f', value.abs)}"
      end

      def date(value)
        value.to_s
      end
    end
  end
end
