module GTD
  module Action
    HELP_TEXT = <<~HELP
      gtd-action - Todoist CLI wrapper for GTD actions/tasks

      Commands:
        list                    List tasks with project and parent context
          --filter, -f FILTER     Todoist filter syntax

        add [TEXT]              Add a new task
          --text, -t TEXT         Task text (can also be provided as positional arg)
          --project, -P NAME      Project name (required; leading # and case are ignored)
          --priority, -p LEVEL    Priority: urgent, high, normal, waiting (default: normal)
          --date, -d DATE         Due date
          --deadline DATE         Hard cutoff (YYYY-MM-DD)
          --section, -S NAME      Section name
          --labels, -l LABELS     Label names (comma-separated)
          --description, -D TEXT  Task description/notes
          --parent, -R ID         Parent task ID (creates subtask)
          --force                 Skip label validation

        complete [ID]           Mark task complete
          --id, -i ID             Task ID (can also be provided as positional arg)

        reopen [ID]             Reopen a completed task (alias: uncomplete)
          --id, -i ID             Task ID (can also be provided as positional arg)

        delete                  Delete a task (refuses unacknowledged active subtasks)
          --id, -i ID             Task ID (required)
          --expect-descendants IDS  Exact comma-separated active descendant IDs approved for deletion

        modify                  Modify a task
          --id, -i ID             Task ID (required)
          --text, -t TEXT         New task text
          --priority, -p LEVEL    New priority (urgent, high, normal, waiting)
          --date, -d DATE         New due date
          --clear-date            Remove due date
          --deadline DATE         New hard cutoff (YYYY-MM-DD)
          --clear-deadline        Remove deadline
          --project, -P NAME      Move to project
          --section, -S NAME      Move to section (requires --project)
          --labels, -l LABELS     New labels
          --description, -D TEXT  New description/notes

        show [ID]               Show task details
          --id, -i ID             Task ID (can also be provided as positional arg)

        projects                List all projects

        project-show [ID]       Show project details
          --id, -i ID             Project ID (can also be provided as positional arg)

        project-archive [ID]    Archive a completed project
          --id, -i ID             Project ID (can also be provided as positional arg)

        project-unarchive [ID]  Restore an archived project
          --id, -i ID             Project ID (can also be provided as positional arg)

        project-add             Create a project under an existing project
          --name, -n NAME         Project name (required)
          --parent-id ID          Parent project ID (required; cannot be top-level Speedshop)

        project-update          Update a project name
          --id, -i ID             Project ID (required)
          --name, -n NAME         New name (required)

        project-delete          Delete a project
          --id, -i ID             Project ID (required)
          --expect-name NAME      Exact current project name (required safety check)

        section-list            List sections in a project
          --project, -P NAME      Project name (required)

        section-add             Create a section in a project
          --name, -n NAME         Section name (required)
          --project, -P NAME      Project name (required)

        section-move            Move a task to a section
          --id, -i ID             Task ID (required)
          --project, -P NAME      Project name (required)
          --section, -S NAME      Target section name (required)

        section-delete          Delete a section (moves tasks to project inbox)
          --id, -i ID             Section ID (required)

        labels                  List all labels (contexts)

        label-add               Create a label
          --name, -n NAME         Label name (required)

        label-update            Update a label name
          --id, -i ID             Label ID (required)
          --name, -n NAME         New name (required)

        label-delete            Delete a label
          --id, -i ID             Label ID (required)

        task-comments           List comments on a task
          --id, -i ID             Task ID (required)

        project-comments        List comments on a project
          --id, -i ID             Project ID (required)

        task-comment-add        Add a comment to a task
          --id, -i ID             Task ID (required)
          --text, -t TEXT         Comment text (required)

        project-comment-add     Add a comment to a project
          --id, -i ID             Project ID (required)
          --text, -t TEXT         Comment text (required)

        comment-delete          Delete a comment
          --id, -i ID             Comment ID (required)

        completed               List recently completed items
          --project, -P NAME      Filter by project name
          --limit, -L NUM         Max items to return (default: 30)

        activity                Show activity log
          --limit, -L NUM         Max events to return (default: 30)

        inbox                   List inbox items with descriptions, comments, and attachments
        waiting                 List waiting-for items (P4)
        overdue                 List tasks past their due date
        dusty                   List undated tasks created more than 90 days ago
        duplicates              List groups of tasks with identical normalized text

      Priority mapping (Todoist app view; output and filters use these UI numbers):
        urgent  = P1  absolute highest; only when the user explicitly asks
        high    = P2  someone is waiting on me, or it loses value the longer it sits
        normal  = P3  ordinary next action (default)
        waiting = P4  blocked or waiting on someone else
      The raw API inverts these (API 4 = P1, API 1 = P4); the wrapper hides that.
    HELP

    HELP_ALIASES = {
      'l' => 'list',
      'a' => 'add',
      'c' => 'complete',
      'close' => 'complete',
      'uncomplete' => 'reopen',
      'd' => 'delete',
      'm' => 'modify',
      'contexts' => 'labels',
      'project-create' => 'project-add',
      'project-rename' => 'project-update',
      'project-remove' => 'project-delete',
      'label-create' => 'label-add',
      'label-rename' => 'label-update',
      'label-remove' => 'label-delete',
      'section-create' => 'section-add'
    }.freeze

    def self.subcommand_help(command)
      canonical = HELP_ALIASES.fetch(command, command)
      start_index = HELP_TEXT.lines.index { |line| line.match?(/^  #{Regexp.escape(canonical)}(?:\s|$)/) }
      return HELP_TEXT unless start_index

      lines = HELP_TEXT.lines
      block = ["gtd-action - Todoist CLI wrapper for GTD actions/tasks\n\n", "Usage:\n"]
      block << lines[start_index].sub(/^  /, '  gtd-action ')

      lines[(start_index + 1)..].each do |line|
        break if line.match?(/^  \S/) || line.match?(/^Priority mapping/)

        block << line.sub(/^    /, '    ')
      end

      block.join
    end
  end
end
