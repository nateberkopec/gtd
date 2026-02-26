module GTD
  module Action
    module SyncCommands
      def list_completed(options)
        params = default_completed_date_range
        params[:limit] = options[:limit] if options[:limit]

        if options[:project]
          proj_id = @api.lookup_project_id(options[:project])
          raise ArgumentError, "project '#{options[:project]}' not found" unless proj_id
          params[:project_id] = proj_id
        end

        items = @api.get_with_params('tasks/completed/by_completion_date', params)
        items.each do |item|
          task_id = item['task_id'] || item['id']
          completed_at = item['completed_at'] || item['event_date'] || item['completed_date']
          content = item['content'] || item['task_content'] || item['object_name'] || item['task_id']
          puts "#{task_id} [#{completed_at}] #{content}"
        end
        0
      end

      def list_activity(options)
        params = {}
        params[:limit] = options[:limit] if options[:limit]

        events = @api.get_with_params('activities', params)
        events.each do |event|
          extra = event['extra_data']&.dig('content') || event['object_name'] || event['object_id']
          event_date = event['event_date'] || event['created_at']
          puts "#{event_date} #{event['event_type']}:#{event['object_type']} #{extra}"
        end
        0
      end

      private

      def default_completed_date_range
        now = Time.now.utc
        {
          since: (now - (90 * 24 * 60 * 60)).strftime('%Y-%m-%dT%H:%M:%SZ'),
          until: now.strftime('%Y-%m-%dT%H:%M:%SZ')
        }
      end
    end
  end
end
