module GTD
  module Action
    module ProjectCommands
      def list_projects
        projects = @api.get('projects')
        print_project_tree(projects, nil, 0)
        0
      end

      def show_project
        project_id = @positional_args[0] || @options[:id]
        raise ArgumentError, 'project ID required for project-show command' unless project_id

        project = @api.get("projects/#{project_id}")
        print_project_detail(project)
        0
      end

      def set_project_archived(archived)
        project_id = @positional_args[0] || @options[:id]
        raise ArgumentError, 'project ID required' unless project_id
        unless project_id.match?(/\A[A-Za-z0-9_-]+\z/)
          raise ArgumentError, 'project ID must contain only letters, digits, underscores, or hyphens'
        end

        action = archived ? 'archive' : 'unarchive'
        @api.post("projects/#{project_id}/#{action}")
        @mutation_resource_id = project_id
        puts @api.project_url(project_id)
        0
      end

      def add_project(options)
        raise ArgumentError, '--name required for project-add command' unless options[:name]
        raise ArgumentError, '--parent-id required for project-add command' unless options[:parent_id]

        parent = @api.get("projects/#{options[:parent_id]}")
        if speedshop_root?(parent)
          raise Error, 'Projects cannot be added directly under Speedshop'
        end

        payload = { name: options[:name], parent_id: options[:parent_id] }
        response = @api.post('projects', payload)

        if response && response['id']
          puts @api.project_url(response['id'])
        end
        0
      end

      def update_project(options)
        raise ArgumentError, '--id required for project-update command' unless options[:id]
        raise ArgumentError, '--name required for project-update command' unless options[:name]

        payload = { name: options[:name] }
        @api.post("projects/#{options[:id]}", payload)
        puts @api.project_url(options[:id])
        0
      end

      def delete_project(options)
        raise ArgumentError, '--id required for project-delete command' unless options[:id]
        raise ArgumentError, '--expect-name required for project-delete command' unless options[:expect_name]

        project = @api.get("projects/#{options[:id]}")
        unless project['name'] == options[:expect_name]
          raise Error, "Project name mismatch: expected #{options[:expect_name].inspect}, got #{project['name'].inspect}"
        end

        @api.delete("projects/#{options[:id]}")
        puts "Deleted project: #{project['name']} (#{options[:id]})"
        0
      end

      private

      def speedshop_root?(project)
        project['name'] == 'Speedshop' && !project['parent_id']
      end

      def print_project_tree(projects, parent_id, depth)
        parent_str = parent_id.nil? ? 'null' : parent_id.to_s

        projects
          .select { |p| (p['parent_id'] || 'null').to_s == parent_str }
          .each do |project|
            indent = '  ' * depth
            puts "#{indent}#{project['id']} ##{project['name']}"
            print_project_tree(projects, project['id'], depth + 1)
          end
      end

      def print_project_detail(project)
        puts "ID:     #{project['id']}"
        puts "Name:   #{project['name']}"
        puts "Archived: #{project['is_archived']}" if project.key?('is_archived')
        puts "Parent: #{project['parent_id']}" if project['parent_id']
        puts "Color:  #{project['color']}" if project['color']
        puts "URL:    #{project['url']}"
      end
    end
  end
end
