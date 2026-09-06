module GTD
  module Action
    module ArgParser
      VALUE_FLAGS = {
        '--filter' => :filter, '-f' => :filter, '--text' => :text, '-t' => :text,
        '--id' => :id, '-i' => :id, '--name' => :name, '-n' => :name,
        '--expect-name' => :expect_name, '--expect-descendants' => :expect_descendants, '--parent-id' => :parent_id,
        '--parent' => :parent_id, '-R' => :parent_id, '--priority' => :priority,
        '-p' => :priority, '--date' => :date, '-d' => :date, '--deadline' => :deadline,
        '--project' => :project, '-P' => :project, '--section' => :section, '-S' => :section,
        '--labels' => :labels, '-l' => :labels, '--description' => :description,
        '-D' => :description, '--limit' => :limit, '-L' => :limit
      }.freeze
      BOOL_FLAGS = {'--help' => :help, '-h' => :help, '--clear-date' => :clear_date,
                    '--clear-deadline' => :clear_deadline, '--force' => :force,
                    '--receipt-json' => :receipt_json}.freeze
      GROUPS = {
        list: %i[filter], add: %i[text project priority date deadline section labels description parent_id force],
        modify: %i[id text priority date clear_date deadline clear_deadline project section labels description],
        id: %i[id], delete: %i[id expect_descendants], project_add: %i[name parent_id], project_update: %i[id name],
        project_delete: %i[id expect_name], project: %i[project], section_add: %i[name project],
        section_move: %i[id project section], name: %i[name], comment_add: %i[id text],
        completed: %i[project limit], limit: %i[limit], none: []
      }.freeze
      COMMAND_GROUP = {
        'list'=>:list, 'l'=>:list, 'add'=>:add, 'a'=>:add, 'modify'=>:modify, 'm'=>:modify,
        'delete'=>:delete, 'd'=>:delete,
        'project-add'=>:project_add, 'project-create'=>:project_add, 'project-update'=>:project_update,
        'project-rename'=>:project_update, 'project-delete'=>:project_delete, 'project-remove'=>:project_delete,
        'section-list'=>:project, 'section-add'=>:section_add, 'section-create'=>:section_add,
        'section-move'=>:section_move, 'label-add'=>:name, 'label-create'=>:name,
        'label-update'=>:project_update, 'label-rename'=>:project_update,
        'task-comment-add'=>:comment_add, 'project-comment-add'=>:comment_add,
        'completed'=>:completed, 'activity'=>:limit
      }.freeze
      ID_COMMANDS = %w[complete c close reopen uncomplete show project-show project-archive project-unarchive section-delete label-delete label-remove task-comments project-comments comment-delete].freeze
      ZERO_POSITIONALS = %w[projects project-add project-create project-update project-rename project-delete project-remove labels contexts label-add label-create label-update label-rename label-delete label-remove section-list section-add section-create section-move section-delete task-comments project-comments task-comment-add project-comment-add comment-delete completed activity inbox waiting overdue dusty duplicates].freeze

      private

      def parse_args(argv)
        raise ArgumentError, 'command must come before flags' if argv.first&.start_with?('-') && !%w[-h --help].include?(argv.first)
        @command = argv.shift
        allowed = GROUPS.fetch(COMMAND_GROUP[@command] || (ID_COMMANDS.include?(@command) ? :id : :none)) + %i[help receipt_json]
        seen = {}
        until argv.empty?
          arg = argv.shift
          unless arg.start_with?('-')
            @positional_args << arg
            next
          end
          key = VALUE_FLAGS[arg] || BOOL_FLAGS[arg] || raise(ArgumentError, "unknown flag #{arg} for #{@command || 'command'}")
          raise ArgumentError, "flag #{arg} is not valid for #{@command}" unless allowed.include?(key)
          raise ArgumentError, "duplicate flag #{arg}" if seen[key]
          seen[key] = true
          if VALUE_FLAGS.key?(arg)
            value = argv.shift
            raise ArgumentError, "#{arg} requires a value" if value.nil? || value.start_with?('-')
            value = Integer(value) if key == :limit
            value = value.downcase if key == :priority
            @options[key] = value
          else
            @options[key] = true
          end
        end
        max = @command && (ZERO_POSITIONALS.include?(@command) ? 0 : (@command == 'add' || @command == 'a' ? Float::INFINITY : 1))
        raise ArgumentError, "extra positional argument for #{@command}" if max && @positional_args.size > max
        raise ArgumentError, 'use either a positional ID or --id' if @options[:id] && !@positional_args.empty?
      rescue ArgumentError => e
        raise ArgumentError, e.message.start_with?('invalid value for Integer') ? '--limit requires an integer' : e.message
      end
    end
  end
end
