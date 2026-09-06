require_relative 'api_client'
require_relative 'arg_parser'
require_relative 'help_text'
require_relative 'project_lookup'
require_relative 'task_commands'
require_relative 'queue_commands'
require_relative 'project_commands'
require_relative 'label_commands'
require_relative 'section_commands'
require_relative 'comment_commands'
require_relative 'sync_commands'
require_relative '../mutation'

module GTD
  module Action
    class Error < StandardError; end
    class UnknownCommand < Error; end

    class CLI
      MUTATIONS = %w[add a complete c close reopen uncomplete delete d modify m project-archive project-unarchive project-add project-create project-update project-rename project-delete project-remove label-add label-create label-update label-rename label-delete label-remove section-add section-create section-move section-delete task-comment-add project-comment-add comment-delete].freeze
      include ArgParser
      include ProjectLookup
      include TaskCommands
      include QueueCommands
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
        result = dispatch
        if result.zero? && MUTATIONS.include?(@command) && !@options[:help]
          GTD::Mutation.record(tool: 'action', action: @command, resource_type: @command == 'section-move' ? 'task' : (@command.include?('comment') ? 'comment' : (@command[/\A(?:project|label|section)/] || 'task')),
                               resource_id: @mutation_resource_id || (@options[:id] unless %w[task-comment-add project-comment-add].include?(@command)) || (@positional_args.first if %w[complete c close reopen uncomplete].include?(@command)),
                               print: @options[:receipt_json])
        end
        result
      end

      def dispatch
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
        when 'project-archive', 'project-unarchive'
          set_project_archived(@command == 'project-archive')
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
        when 'overdue'
          list_overdue
        when 'dusty'
          list_dusty
        when 'duplicates'
          list_duplicates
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

        prepare_task_summaries(tasks, complete_inventory: !@options[:filter])
        tasks.each { |task| print_task_line(task) }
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

        verify_task_descendants!(@options[:id], @options[:expect_descendants])
        @api.delete("tasks/#{@options[:id]}")
        puts @api.task_url(@options[:id])
        0
      end
    end
  end
end
