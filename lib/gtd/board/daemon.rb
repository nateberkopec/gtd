require 'digest'
require_relative 'store'
require_relative 'job'
require_relative 'prompts'
require_relative 'usage'
require_relative 'pi_settings'

module GTD
  module Board
    # Owns the Pi subprocesses, the slot scheduler, and every write to card directories that the
    # agents do not make themselves. Runs a tick loop: consume commands, schedule, pump events.
    class Daemon
      TICK = 0.2
      NUDGE = 'Your turn ended without handing the card back. Finish by calling card_update with state "needs_me" (when you need a decision or answer) or "done" (when the accepted action is complete and verified).'.freeze
      EXECUTOR_PREFLIGHT = 'executor-preflight'.freeze
      EXECUTOR_GATHERERS = %w[gatherer-email gatherer-todoist gatherer-tickler].freeze

      attr_reader :store, :agents, :max_concurrency

      def initialize(store:, agents: Agent.all, max_concurrency: Integer(ENV.fetch('GTD_BOARD_CONCURRENCY', 10)), logger: $stderr)
        @store = store
        @agents = agents
        @max_concurrency = max_concurrency
        @logger = logger
        @queue = []
        @running = {}
        @executor_ready = false
        @stopping = false
      end

      def run
        PiSettings.disable_ding
        log "daemon started; board at #{store.root.path}; pi is #{PiProcess.binary}"
        boot
        write_pool
        trap('TERM') { @stopping = true }
        trap('INT') { @stopping = true }
        tick until @stopping
      ensure
        stop_agents
        write_pool
      end

      def stop_agents
        processes = @running.values.filter_map(&:process)
        processes << @chief.process if @chief&.process
        processes.uniq.each do |process|
          process.stop
        rescue StandardError => e
          log "agent shutdown failed: #{e.class}: #{e.message}"
        end
        @running.clear
        @chief = nil
      end

      def tick
        store.consume_commands.each { |command| handle(command) }
        ensure_chief
        schedule_proposals
        fill_slots
        pump_events
        relay_to_chief
        write_pool
        sleep TICK
      end

      # Commands from the web app (and tests).

      def handle(command)
        case command['type']
        when 'start' then reset_board
        when 'chief' then tell_chief(command['text'], from_user: true)
        when 'launch' then launch(command['agent'], command['card'])
        when 'step' then set_step(command['step'], command['status'])
        when 'wipe' then wipe_board
        when 'accept_all' then accept_all
        when 'act' then act(command['card'], command['button'], command['text'])
        when 'message' then message(command['card'], command['text'])
        when 'abort' then abort_card(command['card'])
        else log "unknown command #{command.inspect}"
        end
      rescue StandardError => e
        log "command #{command['type']} failed: #{e.class}: #{e.message}"
        store.emit('error', "#{command['type']} failed: #{e.message}", card: command['card'])
      end

      # The chief of staff: one long-lived session per board session. It launches every other
      # agent through the launch_agent tool and talks to the user through its plain text replies.

      # Boot never wipes: a session survives a daemon restart. Cards that were mid-execution are
      # marked stuck, and the chief is told it is resuming.
      def boot
        store.cards.select { |card| card.state == 'working' }.each do |card|
          card.transition('stuck').apply('error' => 'The daemon restarted while this card was executing; press a button to retry').save
        end
        @all_done_announced = true
      end

      # There is always exactly one chief. A fresh one is started on an empty board (after a wipe)
      # or told to resume when the previous one died or the daemon restarted with cards present.
      def ensure_chief
        return if @chief
        cards = store.cards
        prompt = cards.empty? ? Prompts.chief_ready : Prompts.chief_resumed(cards)
        @chief = Job.new(key: 'chief', agent: agents.fetch('chief'), kind: 'chief', prompt: prompt,
                         session_dir: File.join(store.root.job_dir('chief'), 'session'))
        @chief.start(root: store.root, log: File.join(store.root.path, 'pi.log'))
        @chief_busy = true
        store.emit('chief', 'Chief of staff started', job: 'chief')
      end

      # Full reset on request: wipe everything and start over with a fresh chief.
      def reset_board
        wipe_board
        store.update_board { |board| board['started_at'] = Clock.now }
        ensure_chief
      end

      def wipe_board
        @running.each_value { |job| job.process.stop }
        @running.clear
        @queue.clear
        @executor_ready = false
        @chief&.process&.stop
        @chief = nil
        @pending_relay = []
        store.wipe
        store.emit('board', 'Board wiped')
      end

      def tell_chief(text, from_user: false)
        return store.emit('chief', 'No session running; press Start', job: 'chief') unless @chief&.process&.alive?
        store.emit('chief', from_user ? "You: #{text}" : text, job: 'chief')
        @chief.process.write({'type' => 'prompt', 'message' => text, 'streamingBehavior' => 'followUp'})
      end

      def set_step(step, status)
        raise Error, "unknown step #{step.inspect}; steps are #{Store::STEPS.join(', ')}" unless Store::STEPS.include?(step)
        raise Error, "unknown status #{status.inspect}" unless Store::STEP_STATES.include?(status)
        store.update_board { |board| board['steps'][step] = status }
        store.emit('board', "Step #{step}: #{status.tr('_', ' ')}", job: 'chief')
      end

      def launch(name, card_id)
        agent = agents.fetch(name) { raise Error, "no agent definition for #{name}" }
        if card_id.to_s.empty?
          if EXECUTOR_GATHERERS.include?(name) && !@executor_ready
            enqueue_board_job(EXECUTOR_PREFLIGHT, Prompts.executor_preflight)
          end
          prompt = agent.audit? ? Prompts.audit : name == 'finisher' ? Prompts.finisher : Prompts.gatherer
          enqueue_board_job(name, prompt)
        else
          card = store.card(card_id) or raise Error, "no card #{card_id}"
          return if @running.key?(card.id) || @queue.any? { |job| job.key == card.id }
          enqueue(Job.new(key: card.id, agent: agent, kind: 'propose', prompt: Prompts.propose(card),
                          session_dir: card.session_dir, card_id: card.id))
        end
      end

      # Once every card on the board is done, tell the chief once; say it again after new cards arrive.
      def announce_all_done
        cards = store.cards
        open = cards.any? { |card| card.state != 'done' }
        @all_done_announced = false if open || cards.empty?
        return if open || cards.empty? || @all_done_announced || @running.any? || @queue.any?
        @all_done_announced = true
        (@pending_relay ||= []) << 'All cards on the board are done.'
      end

      # Board-level agents report back to the chief when they finish, with the cards that still
      # need a shepherd, so the chief can launch the next round without polling.
      # The chief is kept informed of what the daemon did on its own (shepherds launched, agents
      # finished, everything done), batched per chief turn so it never gets a message mid-turn.
      def relay_to_chief
        announce_all_done
        return unless @chief && !@chief_busy && @pending_relay&.any?
        lines = @pending_relay.dup
        @pending_relay.clear
        tell_chief("[board] " + lines.join("\n"))
      end

      def accept_all
        store.cards.select { |card| card.state == 'needs_me' && !card.awaiting_answer? && card.buttons.any? }.each do |card|
          act(card.id, card.buttons.first['label'], nil)
        end
      end

      def act(card_id, button, text)
        card = store.card(card_id) or return
        return if @running.key?(card.id) || @queue.any? { |job| job.key == card.id }
        card.transition('working').save
        store.emit('card', "You chose: #{button}#{text.to_s.empty? ? '' : " (#{text})"}", card: card.id)
        enqueue(Job.new(key: card.id, agent: owner_agent(card), kind: 'act', prompt: Prompts.act(card, button, text),
                        session_dir: card.session_dir, card_id: card.id))
      end

      def message(card_id, text)
        card = store.card(card_id) or return
        return if text.to_s.strip.empty?
        if (job = @running[card.id])
          job.process.steer(text)
          store.emit('card', "You said: #{text}", card: card.id)
          return
        end
        card.transition('working').save
        store.emit('card', "You said: #{text}", card: card.id)
        enqueue(Job.new(key: card.id, agent: owner_agent(card), kind: 'message', prompt: Prompts.message(card, text),
                        session_dir: card.session_dir, card_id: card.id))
      end

      def abort_card(card_id)
        card = store.card(card_id) or return
        @queue.reject! { |job| job.key == card.id }
        if (job = @running.delete(card.id))
          job.process.stop
          store.emit('job', 'Aborted', card: card.id, job: job.key)
        end
        card.transition('stuck').apply('error' => 'Aborted').save
      end

      # Scheduling.

      # Every gathered card gets a shepherd as soon as it exists. This is the one launch that never
      # involves a judgment, so it does not wait for a chief turn; the chief is told afterwards.
      def schedule_proposals
        store.cards.each do |card|
          next unless card.state == 'gathered' && card.owner['agent'] == 'shepherd'
          next if card.data['proposed_at'] || @running.key?(card.id) || @queue.any? { |job| job.key == card.id }
          enqueue(Job.new(key: card.id, agent: agents.fetch('shepherd'), kind: 'propose', prompt: Prompts.propose(card, store.cards),
                          session_dir: card.session_dir, card_id: card.id))
          card.data['proposed_at'] = Clock.now
          card.save
          (@pending_relay ||= []) << "Shepherd launched for new card #{card.id}: #{card.title}"
        end
      end

      def enqueue_board_job(name, prompt)
        agent = agents.fetch(name) { raise Error, "no agent definition for #{name}" }
        return if @running.key?(name) || @queue.any? { |job| job.key == name }
        enqueue(Job.new(key: name, agent: agent, kind: 'board', prompt: prompt, session_dir: File.join(store.root.job_dir(name), 'session')))
      end

      def enqueue(job)
        @queue << job
        @queue.sort_by!.with_index { |queued, index| [queued.priority, index] }
        store.emit('job', "Queued #{job.kind}", card: job.card_id, job: job.key)
      end

      def fill_slots
        while @running.size < max_concurrency && (job = dequeue_runnable_job)
          begin
            job.start(root: store.root, log: File.join(store.root.path, 'pi.log'))
          rescue StandardError => e
            log "could not start #{job.key}: #{e.class}: #{e.message}"
            store.emit('error', "Could not start agent: #{e.message}", card: job.card_id, job: job.key)
            job.process&.stop
            if !job.board_job? && (card = store.card(job.card_id))
              card.transition('stuck').apply('error' => "Could not start agent: #{e.message}").save
            end
            executor_preflight_failed("could not start: #{e.message}") if executor_preflight?(job)
            next
          end
          @running[job.key] = job
          store.emit('job', "Started #{job.agent.name} (#{job.kind})", card: job.card_id, job: job.key)
        end
      end

      def dequeue_runnable_job
        index = @queue.index { |job| @executor_ready || !EXECUTOR_GATHERERS.include?(job.agent.name) }
        index && @queue.delete_at(index)
      end

      # Event handling.

      def pump_events
        @running.each_value.to_a.each do |job|
          job.process.events.each { |event| handle_event(job, event) }
        end
        @chief&.process&.events&.each { |event| handle_chief_event(event) }
      end

      def handle_chief_event(event)
        case event['type']
        when 'agent_start' then @chief_busy = true
        when 'agent_settled' then @chief_busy = false
        when 'tool_execution_start'
          @chief.last_tool = describe_tool(event)
          @chief.last_tool_at = Clock.now
          store.emit('tool', @chief.last_tool, job: 'chief')
        when 'agent_end'
          store.emit('chief', 'Chief replied', job: 'chief')
        when 'extension_error'
          store.emit('error', event['error'].to_s, job: 'chief')
        when 'process_exit'
          store.emit('error', 'Chief of staff exited; starting another', job: 'chief')
          @chief.process.stop
          @chief = nil
        end
      end

      def handle_event(job, event)
        case event['type']
        when 'tool_execution_start'
          job.last_tool = describe_tool(event)
          job.last_tool_at = Clock.now
          store.emit('tool', job.last_tool, card: job.card_id, job: job.key)
        when 'tool_execution_end'
          check_executor_connection(job, event)
          check_handback(job) if event['toolName'].to_s.start_with?('card_')
          wipe_requested(job) if event['toolName'] == 'board_wipe'
        when 'agent_settled'
          settle(job)
        when 'extension_error'
          store.emit('error', event['error'].to_s, card: job.card_id, job: job.key)
        when 'process_exit'
          finish(job, reason: 'exited')
        end
      end

      def describe_tool(event)
        args = event['args'] || {}
        detail = args['command'] || args['path'] || args['title'] || args['state'] || args.values.first.to_s
        "#{event['toolName']} #{detail}".strip[0, 140]
      end

      def check_executor_connection(job, event)
        return unless executor_preflight?(job) && event['toolName'] == 'mcp'
        details = event.dig('result', 'details') || {}
        return unless details['mode'] == 'connect' && !details['error']
        @executor_ready = true
      end

      def check_handback(job)
        return if job.board_job?
        card = store.card(job.card_id) or return
        return unless card.handed_back?
        job.handed_back = true
        store.emit('card', card.state == 'done' ? 'Done' : 'Needs you', card: card.id, job: job.key)
        finish(job, reason: 'handback')
      end

      def wipe_requested(job)
        store.emit('board', 'Finisher requested wipe', job: job.key)
        finish(job, reason: 'wipe')
        wipe_board
      end

      def settle(job)
        return finish(job, reason: 'settled') if job.board_job?
        card = store.card(job.card_id) or return finish(job, reason: 'card gone')
        return if job.handed_back || card.handed_back?
        if job.nudged
          card.transition('stuck').apply('error' => 'Agent finished without handing the card back').save
          store.emit('card', 'Stuck: no hand-back', card: card.id, job: job.key)
          finish(job, reason: 'stuck')
        else
          job.nudged = true
          job.process.prompt(NUDGE)
          store.emit('job', 'Nudged for hand-back', card: card.id, job: job.key)
        end
      end

      def finish(job, reason:)
        return unless @running.delete(job.key)
        executor_preflight_failed(reason) if executor_preflight?(job) && !@executor_ready
        job.process.stop
        store.emit('job', "Finished (#{reason})", card: job.card_id, job: job.key)
        record_usage(job)
        record_audit(job) if job.agent.audit?
        store.update_board { |board| (board['gathered'] |= [job.agent.name]) } if job.agent.gatherer?
        if executor_preflight?(job) && @executor_ready
          (@pending_relay ||= []) << 'Executor authentication verified; launching its gatherers.'
        elsif job.board_job? && ![EXECUTOR_PREFLIGHT, 'finisher'].include?(job.agent.name)
          (@pending_relay ||= []) << "Agent #{job.agent.name} finished (#{reason})."
        end
        if !job.board_job? && (card = store.card(job.card_id)) && card.state == 'working'
          card.transition('stuck').apply('error' => "Agent stopped (#{reason}) without handing the card back").save
        end
      end

      # One line per finished run in logs/board-usage.jsonl, plus the running session total in
      # board.json so the page and the finisher's report can show it.
      def record_usage(job)
        run_usage = Usage.for_session_dir(job.session_dir)
        total = Usage.for_board(store.root)
        store.update_board { |board| board['usage'] = total }
        line = {'ts' => Clock.now, 'job' => job.key, 'agent' => job.agent.name, 'card' => job.card_id, 'kind' => job.kind,
                'run' => run_usage, 'session_total' => total}
        path = File.join(Root.repo, 'logs', 'board-usage.jsonl')
        FileUtils.mkdir_p(File.dirname(path))
        File.open(path, 'a') { |file| file.puts(JSON.generate(line)) }
        store.emit('usage', "#{job.agent.name}: #{Usage.format(run_usage)}; session #{Usage.format(total)}", card: job.card_id, job: job.key)
      rescue StandardError => e
        log "usage accounting failed for #{job.key}: #{e.message}"
      end

      def executor_preflight?(job)
        job.agent.name == EXECUTOR_PREFLIGHT
      end

      def executor_preflight_failed(reason)
        blocked = @queue.select { |job| EXECUTOR_GATHERERS.include?(job.agent.name) }
        @queue -= blocked
        return if blocked.empty?
        names = blocked.map { |job| job.agent.name }.join(', ')
        message = "Executor authentication failed (#{reason}); not launching #{names}"
        store.emit('error', message, job: EXECUTOR_PREFLIGHT)
        (@pending_relay ||= []) << message
      end

      def record_audit(job)
        store.update_board { |board| (board['audits'] |= [job.agent.name]) }
      end

      def owner_agent(card)
        agents.fetch(card.owner['agent'] || 'shepherd')
      end

      def write_pool
        titles = store.cards.to_h { |card| [card.id, card.title] }
        chief_rows = @chief ? [@chief.pool_row('Chief of staff')] : []
        store.write_pool({
          'running' => chief_rows + @running.values.map { |job| job.pool_row(titles[job.card_id] || job.agent.description) },
          'queued' => @queue.map { |job| job.pool_row(titles[job.card_id] || job.agent.description) },
          'max' => max_concurrency, 'ts' => Clock.now
        })
      end

      def log(text)
        @logger.puts("[#{Clock.now}] #{text}")
      end
    end
  end
end
