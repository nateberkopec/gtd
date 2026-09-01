module GTD
  module Action
    # Named GTD review queues. Each is a single read; the agent decides what to do with the results.
    module QueueCommands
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
    end
  end
end
