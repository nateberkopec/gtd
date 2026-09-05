require 'did_you_mean'
require_relative 'names'

module GTD
  module Action
    module ProjectLookup
      private

      def resolve_project_id!(name)
        project = Names.find(@projects_snapshot ||= @api.get('projects'), name)
        project&.dig('id') || raise(ArgumentError, project_not_found_message(name))
      end

      def resolve_section_id!(project_name, section_name)
        project_id = resolve_project_id!(project_name)
        section = Names.find(@api.get_with_params('sections', project_id: project_id), section_name)
        section&.dig('id') || raise(ArgumentError, section_not_found_message(project_name, section_name))
      end

      def project_not_found_message(name)
        projects = @projects_snapshot ||= @api.get('projects')
        lines = ["project '#{name}' not found."]

        owner = section_owner(name, projects)
        lines << "'#{name}' is a section of project '#{owner}'. Use --project \"#{owner}\" --section \"#{name}\"." if owner

        suggestions = suggest_project_names(name, projects.map { |p| p['name'] })
        lines << "Did you mean: #{suggestions.map { |s| "'#{s}'" }.join(', ')}?" unless suggestions.empty?

        lines << "Run 'gtd-action projects' to see the full project tree."
        lines.join("\n")
      end

      def section_not_found_message(project_name, section_name)
        proj_id = @api.lookup_project_id(project_name)
        names = @api.get_with_params('sections', project_id: proj_id).map { |s| s['name'] }
        message = "section '#{section_name}' not found in project '#{project_name}'."
        return message if names.empty?

        "#{message} Available sections:\n  #{names.join("\n  ")}"
      end

      def suggest_project_names(name, names)
        target = Names.normalize(name)
        spelled = DidYouMean::SpellChecker.new(dictionary: names).correct(name.sub(/\A#+/, '').strip)
        partial = names.select do |candidate|
          normalized = Names.normalize(candidate)
          normalized.include?(target) || target.include?(normalized)
        end

        (spelled + partial).uniq.first(5)
      end

      def section_owner(name, projects)
        section = Names.find(@api.get('sections'), name)
        return unless section

        projects.find { |p| p['id'].to_s == section['project_id'].to_s }&.dig('name')
      end
    end
  end
end
