module GTD
  module Action
    module ArgParser
      private

      def parse_args(argv)
        i = 0
        while i < argv.length
          arg = argv[i]

          if @command.nil? && !arg.start_with?('-')
            @command = arg
          elsif arg.start_with?('-')
            case arg
            when '--help', '-h'
              @options[:help] = true
            when '--filter', '-f'
              @options[:filter] = argv[i + 1]
              i += 1
            when '--text', '-t'
              @options[:text] = argv[i + 1]
              i += 1
            when '--id', '-i'
              @options[:id] = argv[i + 1]
              i += 1
            when '--name', '-n'
              @options[:name] = argv[i + 1]
              i += 1
            when '--expect-name'
              @options[:expect_name] = argv[i + 1]
              i += 1
            when '--parent-id'
              @options[:parent_id] = argv[i + 1]
              i += 1
            when '--parent', '-R'
              @options[:parent_id] = argv[i + 1]
              i += 1
            when '--priority', '-p'
              @options[:priority] = argv[i + 1]&.downcase
              i += 1
            when '--date', '-d'
              @options[:date] = argv[i + 1]
              i += 1
            when '--clear-date'
              @options[:clear_date] = true
            when '--deadline'
              @options[:deadline] = argv[i + 1]
              i += 1
            when '--clear-deadline'
              @options[:clear_deadline] = true
            when '--project', '-P'
              @options[:project] = argv[i + 1]
              i += 1
            when '--section', '-S'
              @options[:section] = argv[i + 1]
              i += 1
            when '--labels', '-l'
              @options[:labels] = argv[i + 1]
              i += 1
            when '--description', '-D'
              @options[:description] = argv[i + 1]
              i += 1
            when '--limit', '-L'
              @options[:limit] = argv[i + 1].to_i
              i += 1
            when '--force'
              @options[:force] = true
            end
          else
            @positional_args << arg
          end

          i += 1
        end
      end
    end
  end
end
