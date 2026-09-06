require 'date'

module GTD
  module Action
    module TaskCommands
      # Keys are the levels the agent types; values are Todoist API priorities,
      # which run opposite to the app: API 4 = P1 in the UI, API 1 = P4.
      PRIORITY_MAP = {
        'urgent' => 4,
        'high' => 3,
        'normal' => 2,
        'waiting' => 1
      }.freeze

      DEFAULT_PRIORITY = 'normal'.freeze

      def add_task(options)
        task_text = options[:text] || @positional_args.join(' ')
        task_text = nil if task_text.empty?
        raise ArgumentError, '--text required for add command' unless task_text

        priority = options[:priority] || DEFAULT_PRIORITY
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

        errors << invalid_priority_message(priority) unless valid_priority?(priority)

        raise ArgumentError, errors.join("\n\n") unless errors.empty?
        validate_task_options!(options)

        payload = { content: task_text, priority: todoist_priority(priority) }
        payload[:due_string] = options[:date] if options[:date]
        payload[:deadline_date] = options[:deadline] if options[:deadline]
        payload[:description] = options[:description] if options[:description]
        payload[:parent_id] = options[:parent_id] if options[:parent_id]

        if options[:project]
          payload[:project_id] = resolve_project_id!(options[:project])
          payload[:section_id] = resolve_section_id!(options[:project], options[:section]) if options[:section]
        end

        if options[:labels]
          labels_array = options[:labels].split(',').map { |l| l.strip.sub(/^@/, '') }
          payload[:labels] = labels_array
        end

        response = @api.post('tasks', payload)

        if response && response['id']
          @mutation_resource_id = response['id']
          puts "#{response['id']} #{task_text}"
          puts @api.task_url(response['id'])
        end
        0
      end

      def modify_task(options)
        raise ArgumentError, '--id required for modify command' unless options[:id]
        validate_task_options!(options)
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

        if options[:deadline]
          update_payload[:deadline_date] = options[:deadline]
        elsif options[:clear_deadline]
          update_payload[:deadline_date] = nil
        end

        if options[:labels]
          labels_array = options[:labels].split(',').map { |l| l.strip.sub(/^@/, '') }
          update_payload[:labels] = labels_array
        end

        move_project_id = nil
        move_section_id = nil

        move_project_id = resolve_project_id!(options[:project]) if options[:project]

        if options[:section]
          raise ArgumentError, '--section requires --project' unless options[:project]

          move_section_id = resolve_section_id!(options[:project], options[:section])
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

      def verify_task_descendants!(task_id, expected_ids)
        raise ArgumentError, 'task ID must contain only letters, digits, underscores, or hyphens' unless task_id.match?(/\A[A-Za-z0-9_-]+\z/)

        expected = expected_ids ? expected_ids.split(',', -1).map(&:strip) : []
        if expected_ids && (expected.empty? || expected.any?(&:empty?) || expected.uniq != expected)
          raise ArgumentError, '--expect-descendants requires nonempty, unique IDs separated by commas'
        end

        children_by_parent = @api.get('tasks').group_by { |task| task['parent_id'].to_s }
        descendants = []
        pending = [task_id.to_s]
        until pending.empty?
          children = children_by_parent.delete(pending.shift) || []
          descendants.concat(children)
          pending.concat(children.map { |task| task['id'].to_s })
        end
        return if descendants.map { |task| task['id'].to_s }.sort == expected.sort

        details = descendants.map { |task| "  #{task['id']} #{task['content']} (parent: #{task['parent_id']})" }
        raise Error, (["Task #{task_id} has #{descendants.size} active descendants; deletion refused."] + details +
          ['Re-fetch and confirm the full scope. Use --expect-descendants ID,ID for all descendants, or omit it if none remain.']).join("\n")
      end

      def validate_task_options!(options)
        raise ArgumentError, '--section requires --project' if options[:section] && !options[:project]
        raise ArgumentError, 'use either --date or --clear-date' if options[:date] && options[:clear_date]
        raise ArgumentError, 'use either --deadline or --clear-deadline' if options[:deadline] && options[:clear_deadline]
        if options[:deadline]
          parsed = Date.iso8601(options[:deadline]) rescue nil
          raise ArgumentError, '--deadline must be a real YYYY-MM-DD date' unless parsed&.iso8601 == options[:deadline]
        end
        if options[:labels] && !options[:force]
          requested = options[:labels].split(',').map { |label| label.strip.sub(/^@/, '') }
          existing = @api.get('labels').map { |label| label['name'].downcase }
          missing = requested.reject { |label| existing.include?(label.downcase) }
          raise ArgumentError, "unknown labels: #{missing.join(', ')}" unless missing.empty?
        end
        return unless options[:project]

        @projects_snapshot ||= @api.get('projects')
        project = Names.find(@projects_snapshot, options[:project])
        return unless project && @projects_snapshot.any? { |candidate| candidate['parent_id'].to_s == project['id'].to_s }

        raise ArgumentError, "project '#{options[:project]}' is not a leaf project"
      end

      # Summary context is shared across the command; never fetch a parent per row.
      def prepare_task_summaries(tasks, complete_inventory: false)
        @summary_tasks = tasks.to_h { |task| [task['id'].to_s, task] }
        missing_parent = tasks.any? do |task|
          task['parent_id'] && !@summary_tasks.key?(task['parent_id'].to_s)
        end
        if missing_parent && !complete_inventory
          inventory = @api.get('tasks').to_h { |task| [task['id'].to_s, task] }
          @summary_tasks = inventory.merge(@summary_tasks)
        end

        @summary_projects = {}
        if tasks.any? { |task| task['project_id'] }
          projects = @projects_snapshot ||= @api.get('projects')
          @summary_projects = projects.to_h { |project| [project['id'].to_s, project] }
        end
      end

      def summary_reference(id, record, field, absent:)
        return absent unless id

        text = record&.dig(field)
        "#{id} #{text.to_s.empty? ? '(unavailable)' : text.inspect}"
      end

      def print_task_line(task)
        parts = ["#{task['id']} [P#{ui_priority(task['priority'])}] #{task['content']}"]
        parts << "  (due: #{task.dig('due', 'string')})" if task['due']
        parts << "  (deadline: #{task.dig('deadline', 'date')})" if task['deadline']
        parts << "  [#{task['labels'].join(', ')}]" if task['labels'] && !task['labels'].empty?
        puts parts.join
        project = summary_reference(task['project_id'], @summary_projects[task['project_id'].to_s], 'name', absent: '(unavailable)')
        parent = summary_reference(task['parent_id'], @summary_tasks[task['parent_id'].to_s], 'content', absent: 'none')
        puts "  Project: #{project}; Parent: #{parent}"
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
        puts "Deadline:    #{task.dig('deadline', 'date')}" if task['deadline']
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
        "invalid --priority '#{priority}'. Use one of: urgent, high, normal, waiting"
      end
    end
  end
end
