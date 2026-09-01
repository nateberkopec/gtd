require_relative 'api_client'
require_relative 'arg_parser'
require_relative 'help_text'
require_relative 'project_lookup'
require_relative 'task_commands'
require_relative 'project_commands'
require_relative 'label_commands'
require_relative 'section_commands'
require_relative 'comment_commands'
require_relative 'sync_commands'

module GTD
  module Action
    class Error < StandardError; end
    class UnknownCommand < Error; end

    class CLI
      include ArgParser
      include TaskCommands
      include ProjectLookup
      include ProjectCommands
      include LabelCommands
      include SectionCommands
      include CommentCommands
      include SyncCommands

      def initialize(argv)
        @api = ApiClient.new
        @command = nil
        @options = {}
        @positional_args = []

        parse_args(argv)
      end

      def run
        if @options[:help]
          puts(@command ? GTD::Action.subcommand_help(@command) : HELP_TEXT)
          return 0
        end

        case @command
        when 'list', 'l'
          list_tasks
        when 'add', 'a'
          add_task(@options)
        when 'complete', 'c', 'close'
          complete_task
        when 'reopen', 'uncomplete'
          reopen_task
        when 'delete', 'd'
          delete_task
        when 'modify', 'm'
          modify_task(@options)
        when 'show'
          show_task
        when 'projects'
          list_projects
        when 'project-show'
          show_project
        when 'project-add', 'project-create'
          add_project(@options)
        when 'project-update', 'project-rename'
          update_project(@options)
        when 'project-delete', 'project-remove'
          delete_project(@options)
        when 'labels', 'contexts'
          list_labels
        when 'label-add', 'label-create'
          add_label(@options)
        when 'label-update', 'label-rename'
          update_label(@options)
        when 'label-delete', 'label-remove'
          delete_label(@options)
        when 'section-list'
          list_sections(@options)
        when 'section-add', 'section-create'
          add_section(@options)
        when 'section-move'
          move_to_section(@options)
        when 'section-delete'
          delete_section(@options)
        when 'task-comments'
          list_task_comments
        when 'project-comments'
          list_project_comments
        when 'task-comment-add'
          add_task_comment(@options)
        when 'project-comment-add'
          add_project_comment(@options)
        when 'comment-delete'
          delete_comment
        when 'completed'
          list_completed(@options)
        when 'activity'
          list_activity(@options)
        when 'inbox'
          list_inbox
        when 'waiting'
          list_waiting
        when 'help', '-h', '--help', nil
          puts HELP_TEXT
          0
        else
          raise UnknownCommand, @command
        end
      end

      private

      def list_tasks
        tasks = if @options[:filter]
          @api.get_with_params('tasks/filter', { query: @options[:filter] })
        else
          @api.get('tasks')
        end

        tasks.each { |t| print_task_line(t) }
        0
      end

      def complete_task
        task_id = @positional_args[0] || @options[:id]
        raise ArgumentError, 'task ID required for complete command' unless task_id

        @api.post("tasks/#{task_id}/close")
        puts @api.task_url(task_id)
        0
      end

      def delete_task
        raise ArgumentError, '--id required for delete command' unless @options[:id]

        @api.delete("tasks/#{@options[:id]}")
        puts @api.task_url(@options[:id])
        0
      end

      def list_inbox
        inbox_id = @api.lookup_project_id('Inbox')
        raise Error, 'Inbox project not found' unless inbox_id

        tasks = @api.get_with_params('tasks', { project_id: inbox_id })
        tasks.each { |t| print_task_line(t) }
        0
      end

      def list_waiting
        tasks = @api.get_with_params('tasks/filter', { query: 'p4' })
        tasks.each { |t| print_task_line(t) }
        0
      end

    end
  end
end
