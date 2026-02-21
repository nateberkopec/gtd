require 'securerandom'

module GTD
  module Action
    module TaskCommands
      def add_task(options)
        raise ArgumentError, '--text required for add command' unless options[:text]
        raise ArgumentError, '--project required for add command (actions must belong to a project)' unless options[:project]

        unless options[:labels] || options[:force]
          raise ArgumentError, "Did you want to add any context labels? Use 'gtd-action labels' to see available contexts, or use the assign-context skill. If no labels needed, use --force"
        end

        payload = { content: options[:text] }
        payload[:priority] = options[:priority] || 2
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
          puts "#{response['id']} #{options[:text]}"
          puts @api.task_url(response['id'])
        end
        0
      end

      def modify_task(options)
        raise ArgumentError, '--id required for modify command' unless options[:id]

        update_payload = {}
        update_payload[:content] = options[:text] if options[:text]
        update_payload[:priority] = options[:priority] if options[:priority]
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
          uuid = SecureRandom.uuid.delete('-')
          args = { id: options[:id] }
          args[:project_id] = move_project_id if move_project_id
          args[:section_id] = move_section_id if move_section_id

          @api.sync_command(uuid, 'item_move', args)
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
        parts = ["#{task['id']} [P#{task['priority']}] #{task['content']}"]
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
        puts "Priority:    #{task['priority']}"
        puts "Due:         #{task.dig('due', 'string')}" if task['due']
        puts "Labels:      #{task['labels'].join(', ')}" if task['labels'] && !task['labels'].empty?
        puts "URL:         #{task['url']}"
      end
    end
  end
end
