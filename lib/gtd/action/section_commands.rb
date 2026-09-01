module GTD
  module Action
    module SectionCommands
      def list_sections(options)
        raise ArgumentError, '--project required for section-list command' unless options[:project]

        proj_id = resolve_project_id!(options[:project])
        sections = @api.get_with_params('sections', { project_id: proj_id })
        sections.each do |section|
          puts "  #{section['id']} #{section['name']}"
        end
        0
      end

      def add_section(options)
        raise ArgumentError, '--name required for section-add command' unless options[:name]
        raise ArgumentError, '--project required for section-add command' unless options[:project]

        proj_id = resolve_project_id!(options[:project])
        payload = { name: options[:name], project_id: proj_id }
        response = @api.post('sections', payload)

        if response && response['id']
          puts "Created section: #{response['id']} ##{options[:name]} in ##{options[:project]}"
        end
        0
      end

      def move_to_section(options)
        raise ArgumentError, '--id required for section-move command (task ID)' unless options[:id]
        raise ArgumentError, '--project required for section-move command' unless options[:project]
        raise ArgumentError, '--section required for section-move command' unless options[:section]

        section_id = resolve_section_id!(options[:project], options[:section])
        @api.post("tasks/#{options[:id]}/move", section_id: section_id)

        puts "Task #{options[:id]} moved to section: ##{options[:section]}"
        puts @api.task_url(options[:id])
        0
      end

      def delete_section(options)
        raise ArgumentError, '--id required for section-delete command' unless options[:id]

        deleted_id = options[:id]
        @api.delete("sections/#{options[:id]}")
        puts "Deleted section: #{deleted_id}"
        0
      end

    end
  end
end
