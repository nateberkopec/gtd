module GTD
  module Action
    # Named GTD review queues. Each is a single read; the agent decides what to do with the results.
    module QueueCommands
      DUSTY_FILTER = 'created before: -90 days & no date & no deadline'.freeze

      def list_inbox
        inbox_id = @api.lookup_project_id('Inbox')
        raise Error, 'Inbox project not found' unless inbox_id

        tasks = @api.get_with_params('tasks', { project_id: inbox_id })
        tasks.each_with_index do |task, index|
          puts unless index.zero?
          print_inbox_item(task)
        end
        0
      end

      def list_waiting
        print_filter_results('p4')
      end

      def list_overdue
        print_filter_results('overdue')
      end

      def list_dusty
        print_filter_results(DUSTY_FILTER)
      end

      def list_duplicates
        groups = @api.get('tasks')
                     .group_by { |task| normalize_content(task['content']) }
                     .values
                     .select { |group| group.size > 1 }

        if groups.empty?
          puts 'No duplicate tasks found.'
          return 0
        end

        groups.each_with_index do |group, index|
          puts unless index.zero?
          group.each { |task| print_task_line(task) }
        end
        0
      end

      private

      def print_filter_results(query)
        tasks = @api.get_with_params('tasks/filter', { query: query })
        tasks.each { |task| print_task_line(task) }
        0
      end

      def print_inbox_item(task)
        print_task_line(task)
        description = task['description'].to_s
        puts indent_lines("Description: #{description}") unless description.empty?

        @api.get("comments?task_id=#{task['id']}").each do |comment|
          print_comment(comment, indent: '  ')
        end
      end

      def indent_lines(text, indent = '  ')
        text.lines.map { |line| "#{indent}#{line}" }.join
      end

      def normalize_content(content)
        content.to_s.downcase.gsub(/[^\p{Alnum}\s]/, '').squeeze(' ').strip
      end
    end
  end
end
