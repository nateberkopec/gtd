module GTD
  module YNAB
    class SummaryModel
      def confirm?(input)
        %w[y yes].include?(input.to_s.strip.downcase)
      end
    end
  end
end
