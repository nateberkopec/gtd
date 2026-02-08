module GTD
  module Action
    module SyncCommands
      def list_completed(options)
        params = {}
        params[:limit] = options[:limit] if options[:limit]

        if options[:project]
          proj_id = @api.lookup_project_id(options[:project])
          raise ArgumentError, "project '#{options[:project]}' not found" unless proj_id
          params[:project_id] = proj_id
        end

        result = @api.sync_get('completed/get_all', params)
        items = result['items'] || []
        items.each do |item|
          puts "#{item['task_id']} [#{item['completed_at']}] #{item['content']}"
        end
        0
      end

      def list_activity(options)
        params = {}
        params[:limit] = options[:limit] if options[:limit]

        result = @api.sync_get('activity/get', params)
        events = result['events'] || []
        events.each do |event|
          extra = event['extra_data']&.dig('content') || event['object_id']
          puts "#{event['event_date']} #{event['event_type']}:#{event['object_type']} #{extra}"
        end
        0
      end
    end
  end
end
