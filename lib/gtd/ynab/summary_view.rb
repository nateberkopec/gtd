module GTD
  module YNAB
    class SummaryView
      def render(summary)
        [
          'Summary',
          "Processed: #{summary[:processed]} / #{summary[:total]}",
          "Categorized: #{summary[:categorized]}",
          "Approved-only: #{summary[:approved_only]}",
          "Skipped: #{summary[:skipped]}",
          "Pending: #{summary[:pending]}",
          '',
          'Submit to YNAB? [y/n]'
        ].join("\n")
      end
    end
  end
end
