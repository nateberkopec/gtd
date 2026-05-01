module GTD
  module Action
    module TaskCommands
      PRIORITY_MAP = {
        'high' => 3,
        'normal' => 2,
        'waiting' => 1
      }.freeze

      def add_task(options)
        task_text = options[:text] || @positional_args.join(' ')
        task_text = nil if task_text.empty?
        raise ArgumentError, '--text required for add command' unless task_text

        errors = []

        unless options[:project]
          projects = @api.get('projects')
          names = projects.map { |p| p['name'] }.sort
          errors << "--project required for add command. Available projects:\n  #{names.join("\n  ")}"
        end

        unless options[:labels] || options[:force]
          labels = @api.get('labels')
          names = labels.map { |l| l['name'] }.sort
          errors << "--labels required for add command (or use --force to skip). Available labels:\n  #{names.join("\n  ")}"
        end

        if options[:priority]
          errors << invalid_priority_message(options[:priority]) unless valid_priority?(options[:priority])
        elsif !options[:force]
          errors << "--priority required for add command. Use one of: high, normal, waiting"
        end

        raise ArgumentError, errors.join("\n\n") unless errors.empty?

        payload = { content: task_text }
        payload[:priority] = todoist_priority(options[:priority]) if options[:priority]
        payload[:due_string] = options[:date] if options[:date]
        payload[:description] = options[:description] if options[:description]
        payload[:parent_id] = options[:parent_id] if options[:parent_id]

        if options[:project]
          proj_id = @api.lookup_project_id(options[:project])
          raise ArgumentError, "project '#{options[:project]}' not found" unless proj_id

          payload[:project_id] = proj_id

          if options[:section]
            section_id = @api.lookup_section_id(options[:project], options[:section])
            raise ArgumentError, "section '#{options[:section]}' not found in project '#{options[:project]}'" unless section_id

            payload[:section_id] = section_id
          end
        end

        if options[:labels]
          labels_array = options[:labels].split(',').map { |l| l.strip.sub(/^@/, '') }
          payload[:labels] = labels_array
        end

        response = @api.post('tasks', payload)

        if response && response['id']
          puts "#{response['id']} #{task_text}"
          puts @api.task_url(response['id'])
        end
        0
      end

      def modify_task(options)
        raise ArgumentError, '--id required for modify command' unless options[:id]
        raise ArgumentError, invalid_priority_message(options[:priority]) if options[:priority] && !valid_priority?(options[:priority])

        update_payload = {}
        update_payload[:content] = options[:text] if options[:text]
        update_payload[:priority] = todoist_priority(options[:priority]) if options[:priority]
        update_payload[:description] = options[:description] if options[:description]

        if options[:date]
          update_payload[:due_string] = options[:date]
        elsif options[:clear_date]
          update_payload[:due_string] = 'no date'
        end

        if options[:labels]
          labels_array = options[:labels].split(',').map { |l| l.strip.sub(/^@/, '') }
          update_payload[:labels] = labels_array
        end

        move_project_id = nil
        move_section_id = nil

        if options[:project]
          move_project_id = @api.lookup_project_id(options[:project])
          raise ArgumentError, "project '#{options[:project]}' not found" unless move_project_id
        end

        if options[:section]
          raise ArgumentError, '--section requires --project' unless options[:project]

          move_section_id = @api.lookup_section_id(options[:project], options[:section])
          raise ArgumentError, "section '#{options[:section]}' not found in project '#{options[:project]}'" unless move_section_id
        end

        if update_payload.empty? && !move_project_id && !move_section_id
          raise ArgumentError, 'no changes specified for modify command'
        end

        @api.post("tasks/#{options[:id]}", update_payload) unless update_payload.empty?

        if move_project_id || move_section_id
          move_payload = {}
          move_payload[:project_id] = move_project_id if move_project_id
          move_payload[:section_id] = move_section_id if move_section_id

          @api.post("tasks/#{options[:id]}/move", move_payload)
        end

        puts @api.task_url(options[:id])
        0
      end

      def reopen_task
        task_id = @positional_args[0] || @options[:id]
        raise ArgumentError, 'task ID required for reopen command' unless task_id

        @api.post("tasks/#{task_id}/reopen")
        puts @api.task_url(task_id)
        0
      end

      def show_task
        task_id = @positional_args[0] || @options[:id]
        raise ArgumentError, 'task ID required for show command' unless task_id

        task = @api.get("tasks/#{task_id}")
        print_task_detail(task)
        0
      end

      private

      def print_task_line(task)
        parts = ["#{task['id']} [P#{ui_priority(task['priority'])}] #{task['content']}"]
        parts << "  (due: #{task.dig('due', 'string')})" if task['due']
        parts << "  [#{task['labels'].join(', ')}]" if task['labels'] && !task['labels'].empty?
        puts parts.join
      end

      def print_task_detail(task)
        puts "ID:          #{task['id']}"
        puts "Content:     #{task['content']}"
        puts "Description: #{task['description']}" if task['description'] && !task['description'].empty?
        puts "Project:     #{task['project_id']}"
        puts "Section:     #{task['section_id']}" if task['section_id']
        puts "Parent:      #{task['parent_id']}" if task['parent_id']
        puts "Priority:    P#{ui_priority(task['priority'])}"
        puts "Due:         #{task.dig('due', 'string')}" if task['due']
        puts "Labels:      #{task['labels'].join(', ')}" if task['labels'] && !task['labels'].empty?
        puts "URL:         #{task['url']}"
      end

      def todoist_priority(priority)
        PRIORITY_MAP[priority]
      end

      def ui_priority(todoist_priority)
        5 - todoist_priority
      end

      def valid_priority?(priority)
        PRIORITY_MAP.key?(priority)
      end

      def invalid_priority_message(priority)
        "invalid --priority '#{priority}'. Use one of: high, normal, waiting"
      end
    end
  end
end
