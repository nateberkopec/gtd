module GTD
  module Action
    module LabelCommands
      def list_labels
        labels = @api.get('labels')
        labels.each { |l| puts "#{l['id']} @#{l['name']}" }
        0
      end

      def add_label(options)
        raise ArgumentError, '--name required for label-add command' unless options[:name]

        name = options[:name].sub(/^@/, '')
        payload = { name: name }

        response = @api.post('labels', payload)

        if response && response['id']
          puts "Created label: #{response['id']} @#{name}"
        end
        0
      end

      def update_label(options)
        raise ArgumentError, '--id required for label-update command' unless options[:id]
        raise ArgumentError, '--name required for label-update command' unless options[:name]

        name = options[:name].sub(/^@/, '')
        payload = { name: name }

        @api.post("labels/#{options[:id]}", payload)
        puts "Updated label: #{options[:id]} @#{name}"
        0
      end

      def delete_label(options)
        raise ArgumentError, '--id required for label-delete command' unless options[:id]

        deleted_id = options[:id]
        @api.delete("labels/#{options[:id]}")
        puts "Deleted label: #{deleted_id}"
        0
      end

    end
  end
end
