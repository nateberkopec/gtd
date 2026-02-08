module GTD
  module Action
    module CommentCommands
      def list_task_comments
        raise ArgumentError, '--id required for task-comments command' unless @options[:id]

        comments = @api.get("comments?task_id=#{@options[:id]}")
        comments.each { |c| print_comment(c) }
        0
      end

      def list_project_comments
        raise ArgumentError, '--id required for project-comments command' unless @options[:id]

        comments = @api.get("comments?project_id=#{@options[:id]}")
        comments.each { |c| print_comment(c) }
        0
      end

      def add_task_comment(options)
        raise ArgumentError, '--id required for task-comment-add command' unless options[:id]
        raise ArgumentError, '--text required for task-comment-add command' unless options[:text]

        response = @api.post('comments', { task_id: options[:id], content: options[:text] })
        print_comment(response) if response
        0
      end

      def add_project_comment(options)
        raise ArgumentError, '--id required for project-comment-add command' unless options[:id]
        raise ArgumentError, '--text required for project-comment-add command' unless options[:text]

        response = @api.post('comments', { project_id: options[:id], content: options[:text] })
        print_comment(response) if response
        0
      end

      def delete_comment
        raise ArgumentError, '--id required for comment-delete command' unless @options[:id]

        @api.delete("comments/#{@options[:id]}")
        puts "Deleted comment: #{@options[:id]}"
        0
      end

      private

      def print_comment(comment)
        puts "#{comment['id']} [#{comment['posted_at']}] #{comment['content']}"
      end
    end
  end
end
