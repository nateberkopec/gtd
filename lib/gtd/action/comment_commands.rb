require 'cgi'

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
        @mutation_resource_id = response['id'] if response
        print_comment(response) if response
        0
      end

      def add_project_comment(options)
        raise ArgumentError, '--id required for project-comment-add command' unless options[:id]
        raise ArgumentError, '--text required for project-comment-add command' unless options[:text]

        response = @api.post('comments', { project_id: options[:id], content: options[:text] })
        @mutation_resource_id = response['id'] if response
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

      def print_comment(comment, indent: '')
        puts "#{indent}#{comment['id']} [#{comment['posted_at']}] #{comment['content']}"
        print_attachment(comment['file_attachment'], indent) if comment['file_attachment']
      end

      def print_attachment(attachment, indent)
        url = attachment['file_url']
        puts "#{indent}Attachment: #{attachment['file_name']} (#{attachment['file_type']})"
        puts "#{indent}Attachment URL: #{url}"
        return unless html_attachment?(attachment)

        html = download_attachment(url)
        transcription = extract_paragraphs(html) if html
        return if transcription.to_s.empty?

        puts "Transcription: #{transcription}".lines.map { |line| "#{indent}#{line}" }.join
      end

      def html_attachment?(attachment)
        attachment['file_type'] == 'text/html' || attachment['file_name'].to_s.end_with?('.html')
      end

      def download_attachment(url)
        @api.download(url)
      rescue StandardError => e
        warn "Unable to download attachment: #{e.message}"
        nil
      end

      def extract_paragraphs(html)
        html.scan(/<p\b[^>]*>(.*?)<\/p>/im).flatten.filter_map do |paragraph|
          text = paragraph.gsub(/<br\s*\/?>/i, "\n").gsub(/<[^>]+>/, '')
          CGI.unescapeHTML(text).strip.then { |value| value unless value.empty? }
        end.join("\n\n")
      end
    end
  end
end
