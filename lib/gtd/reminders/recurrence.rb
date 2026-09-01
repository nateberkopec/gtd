module GTD
  module Reminders
    # Turns a short English recurrence phrase (or a raw RRULE) into the RRULE
    # string understood by tools/_gtd-reminders/reminder-tool.swift.
    module Recurrence
      class InvalidRule < Error; end

      FREQUENCY_WORDS = {
        'daily' => 'DAILY', 'weekly' => 'WEEKLY', 'monthly' => 'MONTHLY',
        'yearly' => 'YEARLY', 'annually' => 'YEARLY'
      }.freeze
      UNIT_WORDS = { 'day' => 'DAILY', 'week' => 'WEEKLY', 'month' => 'MONTHLY', 'year' => 'YEARLY' }.freeze
      WEEKDAYS = { 'sun' => 'SU', 'mon' => 'MO', 'tue' => 'TU', 'wed' => 'WE', 'thu' => 'TH', 'fri' => 'FR', 'sat' => 'SA' }.freeze
      RRULE_KEYS = %w[FREQ INTERVAL BYDAY BYMONTHDAY UNTIL COUNT].freeze
      DATE_PATTERN = /\A\d{4}-\d{2}-\d{2}\z/

      USAGE = <<~TEXT.strip
        Recurrence rules:
          daily | weekly | monthly | yearly
          every N days|weeks|months|years
          every <weekday>                       e.g. "every friday"
          ... on mon,wed,fri                    weekly rules: weekdays
          ... on 1,15                           monthly rules: days of month
          ... until YYYY-MM-DD | ... N times    optional end
          FREQ=WEEKLY;INTERVAL=2;BYDAY=MO       raw RRULE also accepted
      TEXT

      def self.to_rrule(phrase)
        text = phrase.to_s.strip
        raise InvalidRule, "--repeat needs a rule.\n#{USAGE}" if text.empty?
        return normalize_rrule(text) if text.match?(/\AFREQ=/i)

        Parser.new(text).rrule
      rescue InvalidRule => e
        raise e if e.message.include?('Recurrence rules:')

        raise InvalidRule, "Invalid --repeat rule '#{text}': #{e.message}\n#{USAGE}"
      end

      def self.normalize_rrule(text)
        parts = text.upcase.split(';').map do |part|
          key, value = part.split('=', 2)
          raise InvalidRule, "unsupported RRULE key '#{key}'" unless RRULE_KEYS.include?(key) && value && !value.empty?

          "#{key}=#{value}"
        end
        parts.join(';')
      end

      class Parser
        def initialize(text)
          @tokens = text.downcase.gsub(',', ', ').split
          @interval = 1
          @weekdays = []
          @month_days = []
        end

        def rrule
          parse_frequency
          parse_modifiers until @tokens.empty?
          raise InvalidRule, "use either 'until' or 'N times', not both" if @until_date && @count

          parts = ["FREQ=#{@freq}"]
          parts << "INTERVAL=#{@interval}" if @interval > 1
          parts << "BYDAY=#{@weekdays.join(',')}" unless @weekdays.empty?
          parts << "BYMONTHDAY=#{@month_days.join(',')}" unless @month_days.empty?
          parts << "UNTIL=#{@until_date}" if @until_date
          parts << "COUNT=#{@count}" if @count
          parts.join(';')
        end

        private

        def parse_frequency
          word = @tokens.shift
          if word == 'every'
            parse_every
          elsif FREQUENCY_WORDS.key?(word)
            @freq = FREQUENCY_WORDS[word]
          else
            raise InvalidRule, "expected a frequency, got '#{word}'"
          end
        end

        def parse_every
          word = @tokens.shift
          if word.to_s.match?(/\A\d+\z/)
            @interval = Integer(word)
            word = @tokens.shift
          end
          unit = word.to_s.sub(/s\z/, '')

          if UNIT_WORDS.key?(unit)
            @freq = UNIT_WORDS[unit]
          elsif (code = weekday_code(unit))
            @freq = 'WEEKLY'
            @weekdays << code
          else
            raise InvalidRule, "expected a unit or weekday after 'every', got '#{word}'"
          end
        end

        def parse_modifiers
          word = @tokens.shift
          case word
          when 'on' then parse_on_list
          when 'until' then parse_until
          when /\A\d+\z/ then parse_count(word)
          else raise InvalidRule, "unexpected word '#{word}'"
          end
        end

        def parse_on_list
          items = take_list
          raise InvalidRule, "'on' needs a list of weekdays or days of month" if items.empty?

          items.each do |item|
            if @freq == 'WEEKLY' && (code = weekday_code(item))
              @weekdays << code
            elsif @freq == 'MONTHLY' && item.match?(/\A\d+\z/) && (1..31).cover?(Integer(item))
              @month_days << Integer(item)
            else
              raise InvalidRule, "'on #{item}' does not fit a #{@freq.downcase} rule"
            end
          end
        end

        def take_list
          items = []
          loop do
            token = @tokens.shift
            break if token.nil?

            continues = token.end_with?(',')
            items << token.delete(',') unless token == ','
            break unless continues || @tokens.first == ','
          end
          items.reject(&:empty?)
        end

        def parse_until
          date = @tokens.shift
          raise InvalidRule, "'until' needs a YYYY-MM-DD date" unless date&.match?(DATE_PATTERN)

          @until_date = date
        end

        def parse_count(word)
          raise InvalidRule, "expected 'times' after '#{word}'" unless @tokens.shift == 'times'

          @count = Integer(word)
        end

        def weekday_code(word)
          WEEKDAYS[word.to_s[0, 3]] if word.to_s.length >= 3
        end
      end
    end
  end
end
