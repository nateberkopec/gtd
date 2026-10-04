require 'json'

module GTD
  module Board
    # The first user message each job receives. Agent behaviour lives in .pi/agents/*.md; these
    # only carry the per-run facts: the card and what the user just did.
    module Prompts
      module_function

      def chief_ready
        '[board] The board is empty and ready. Greet the user in one line and wait for instructions.'
      end

      def chief_resumed(cards)
        counts = cards.group_by(&:state).map { |state, group| "#{group.size} #{state}" }.join(', ')
        "[board] Resumed with #{cards.size} card(s) on the board (#{counts}). Cards that were executing are marked stuck; the user can press a button to retry them. Say so in one line and wait for instructions."
      end

      def gatherer
        'Begin. Read your source, then create one card per item (or per related group) with card_create. When the source is empty or fully captured, say so and stop.'
      end

      def executor_preflight
        'Verify that server-1 is connected. Complete authentication if required, confirm the connection succeeds, then stop.'
      end

      def audit
        'Begin. Run your audit over the active Todoist inventory and create one card per finding with card_create, each with a proposal and buttons. If there is nothing to report, say so and stop.'
      end

      def finisher
        'Begin. Read every done card with card_list, write the completion report, then stage the joint YNAB transaction review through Executor. Preserve the board while decisions or blockers remain; call board_wipe only after the review is resolved or explicitly deferred.'
      end

      PROPOSAL_TASK = <<~TEXT.freeze
        Task: Clarify the capture and hand the card back with a proposal.
        Decision labels: Trash, Reference, Someday/Maybe, Read/Review, Next action, Project, Calendar, Waiting-for, Tickler, or Already done. Email may instead use Archive or Blackhole; Todoist may use Complete. Choose only labels that fit, put the recommendation first, and describe the exact operation in each button prompt. For YNAB transaction cards, use the ynab skill's category/approval/Defer choices instead of these capture dispositions.
      TEXT

      def propose(card, others = [])
        <<~PROMPT
          #{PROPOSAL_TASK}
          Capture to analyze:
          #{JSON.pretty_generate(card.to_h)}

          #{board_context(card, others)}
          I'm repeating the task and decision labels for clarity:
          #{PROPOSAL_TASK}
          Read anything you need (the source email, the file, the task's comments) but change nothing. Then call card_update with a summary, buttons (the suggested action first), awaiting_answer when you need an answer before proposing, and state "needs_me".
        PROMPT
      end

      # One line per other card so a shepherd can spot duplicates and related items across the
      # board without reading them.
      def board_context(card, others)
        rows = others.reject { |other| other.id == card.id }.map do |other|
          "- #{other.state}: #{other.title} (#{other.sources.map { |source| source['key'] }.join(', ')})"
        end
        return '' if rows.empty?
        "Other cards on the board right now (mention one in your summary if this item duplicates or relates to it):\n#{rows.join("\n")}\n\n"
      end

      def act(card, button, text)
        note = text.to_s.strip
        <<~PROMPT
          User chose: #{button}#{note.empty? ? '' : "\nNote from user: #{note}"}

          Carry out that decision for card #{card.id}. Verify every write, complete or archive the originating capture last (YNAB transaction cards have no capture to complete or archive; follow the ynab skill's financial approval policy), then call card_update with outcomes (one per source item) and state "done". If you cannot proceed without another decision, call card_update with the question in summary, new buttons, awaiting_answer true, and state "needs_me".
        PROMPT
      end

      def message(card, text)
        <<~PROMPT
          Message from user about card #{card.id}:

          #{text.strip}

          Respond by updating the card: revise the summary and buttons and set state "needs_me", or if the message is an instruction to act, carry it out and set state "done" with outcomes.
        PROMPT
      end
    end
  end
end
