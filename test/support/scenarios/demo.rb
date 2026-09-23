# Demo scenario for fake_pi: a realistic inbox session modelled on real Pi transcripts, with
# no real Todoist, email, Matter, Notes, or calendar behind it. Every agent type has a script.
require 'zlib'
require 'date'

module DemoData
  # A tiny PNG writer so filesystem cards have thumbnails without any image library.
  def self.png(path, width: 320, height: 200, seed: 1)
    rows = (0...height).map do |y|
      pixels = (0...width).flat_map do |x|
        band = ((x / 40) + (y / 40) + seed).odd?
        band ? [235, 237, 240] : [47 + (seed * 37) % 120, 95, 214]
      end
      [0, *pixels].pack('C*')
    end.join
    chunk = lambda do |type, data|
      [data.bytesize].pack('N') + type + data + [Zlib.crc32(type + data)].pack('N')
    end
    File.binwrite(path, "\x89PNG\r\n\x1a\n".b + chunk.call('IHDR', [width, height, 8, 2, 0, 0, 0].pack('NNCCCCC')) +
                        chunk.call('IDAT', Zlib::Deflate.deflate(rows)) + chunk.call('IEND', ''))
    path
  end

  EMAILS = [
    {folder: 'INBOX', id: '121764', from: 'Qpodrjnnxnc <qpo@example.net>', subject: 'はじめまして', body: 'Unsolicited Japanese-language message with no context. Looks like spam.'},
    {folder: 'INBOX', id: '121731', from: 'misha@momentumclubhouse.com', subject: '2.5 hours done, the app is working, keep the streak',
     body: 'Your weekly summary from the Momentum check-in. You completed 2.5 hours of Japanese study and said you intend to repeat the target.'},
    {folder: 'INBOX', id: '121331', from: 'Tsuyuki,Akihiro <akihiro_tsuyuki@weins-toyota.jp>', subject: 'Re: 点検・整備履歴（オイル交換／定期点検）の確認について',
     body: '下記日程でご予約をお取りしました。 ・９月３０日（水）：１５：００～ お受付がありますので１０分ほど早めにご来店をお願いします。'},
    {folder: '+SaneLater', id: '11282', from: "Dead Man's Snitch <billing@deadmanssnitch.com>", subject: 'Your receipt from Dead Man\'s Snitch', body: 'Receipt for $19.00. Paid.'},
    {folder: '+SaneLater', id: '11224', from: 'Jotform <noreply@jotform.com>', subject: 'Take action to keep your data',
     body: 'It has been a while since you accessed your Jotform account. Form data will be removed unless you sign in before October 17, 2026.'}
  ].freeze

  ALERTS = [
    {folder: '+SaneLater', id: '11226', from: 'betterstack.com', subject: 'Sheep: Error Spike Alert - Sep 17, 2026 at 8:29pm UTC', body: '## New incident started ## Please acknowledge the incident.'},
    {folder: '+SaneLater', id: '11227', from: 'betterstack.com', subject: 'Sheep: Error Spike Alert - Sep 17, 2026 at 8:29pm UTC', body: '## Incident resolved ## The incident was automatically resolved after one minute.'}
  ].freeze

  TODOIST = [
    {id: '6hWmRX7MC53Q6jfc', content: 'Pay 20,000', transcription: 'I owe the money bag 20,000.',
     memo: 'https://whispermemos.com/memos/example/2026-09-17T15-59-28~~iPhone~~5-08.m4a/share'},
    {id: '6hWhvfQFJJW6HPVc', content: 'Adopt Pstack piece by piece', transcription: nil, memo: nil},
    {id: '6hWpPXRX57FF75j6', content: 'SearlsSuite', transcription: nil, memo: nil}
  ].freeze

  PROJECTS = "6CrfvJ93J9JXHHGC #Life\n  6CrfvJ92vwPQc7Mq #Other Life Actions\n6CrfvJ92rHF335Fc #Inbox\n6hCP52PXCG3Qvq9j #SG&A\n6hW2g6gCFRJX8gr8 #Threadpilot\n6hCP52jfwv5j9Fmm #Puma\n".freeze
  LABELS = "2152680884 computer\n1074225023 home\n1074225024 errand\n1074225029 anywhere\n2154456717 quick\n2148122803 evening\n2155426241 high_energy\n".freeze
end

FakePi.scenario do |run|
  key = run.card&.source_keys&.first.to_s

  case run.agent
  when 'chief'
    p = run.prompt
    gatherers = %w[gatherer-filesystem gatherer-email gatherer-todoist gatherer-tickler]
    if p.start_with?('[board]')
      ids = p.scan(/^- (\S+): /).flatten
      gathered = GTD::Board::JSONFile.read(run.root.board_file, {}).fetch('gathered', [])
      if p.include?('empty and ready')
        run.say('Board is clear. Say "start" when you want me to gather your inboxes.')
      elsif p.include?('Resumed with')
        run.say("Resumed. #{p[/\((.*?)\)/, 1]}. Stuck cards can be retried with any button.")
      elsif p.include?('All cards on the board are done')
        if run.steps['Priority audit'] == 'in_progress'
          run.step('Priority audit', 'done')
          run.say('Priority audit resolved. Say "finish" to write the report and clear the board.')
        elsif run.steps['Dedup audit'] == 'in_progress'
          run.step('Dedup audit', 'done')
          run.say('Dedup resolved. Say "run the audits" again for the priority audit.')
        else
          run.step('Clarify', 'done') if run.steps['Clarify'] == 'in_progress'
          run.say('Every card is done. Say "run the audits" when you are ready.')
        end
      elsif ids.any?
        ids.each { |id| run.launch('shepherd', card: id) }
        run.step('Clarify', 'in_progress') unless run.steps['Clarify'] == 'in_progress'
        run.step('Gather', 'done') if gathered.size >= 4 && run.steps['Gather'] != 'done'
        run.say("Shepherding #{ids.size} new card#{'s' unless ids.size == 1}. They will land in Needs me as proposals come back.")
      elsif p =~ /Agent (audit-\S+) finished/
        run.say("#{Regexp.last_match(1)} finished. Its cards are in Needs me.")
      else
        run.step('Gather', 'done') if gathered.size >= 4 && run.steps['Gather'] != 'done'
        run.say('Gatherers finished; nothing new to shepherd.')
      end
    elsif p =~ /\A(start|begin|go|gather)\b/i
      run.step('Gather', 'in_progress')
      run.say('Starting the four gatherers: filesystem, email, Todoist, and tickler.')
      gatherers.each { |g| run.launch(g) }
    elsif p =~ /\Arefresh/i
      run.say('Refreshing: gatherers running again.')
      gatherers.each { |g| run.launch(g) }
    elsif p =~ /\Acapture:?\s*(.+)/im
      lines = Regexp.last_match(1).lines.map(&:strip).reject(&:empty?)
      created = lines.map do |line|
        run.card_create(title: line, capture: {text: line}, sources: [{kind: 'freeform', key: "freeform:#{GTD::Board::Ids.generate}", display: line}])
      end
      created.each { |c| run.launch('shepherd', card: c.id) }
      run.say("Captured #{created.size} item#{'s' unless created.size == 1} and sent #{created.size == 1 ? 'it' : 'them'} to shepherds.")
    elsif p =~ /\Aaccept (all|everything)/i
      run.accept_all
      run.say('Accepting every suggested proposal that is not waiting on an answer from you.')
    elsif p =~ /audit/i
      board = GTD::Board::JSONFile.read(run.root.board_file, {'audits' => []})
      open = run.cards.select { |c| c.state != 'done' && !c.owner['agent'].to_s.start_with?('audit-') }
      run.tool('card_list', {}, run.cards.map { |c| {id: c.id, state: c.state, title: c.title} }, delay: 0.3)
      if open.any?
        run.say("Not yet: #{open.size} card#{'s' unless open.size == 1} still need#{'s' if open.size == 1} you (#{open.map(&:title).first(3).join(', ')}).")
      elsif !board['audits'].include?('audit-dedup')
        run.step('Dedup audit', 'in_progress')
        run.launch('audit-dedup')
        run.say('Running the deduplication audit over the active Todoist inventory.')
      elsif run.cards.any? { |c| c.owner['agent'] == 'audit-dedup' && c.state != 'done' }
        run.say('Resolve the dedup cards first, then ask again for the priority audit.')
      elsif !board['audits'].include?('audit-priority')
        run.step('Priority audit', 'in_progress')
        run.launch('audit-priority')
        run.say('Running the priority and deadline audit.')
      else
        run.say('Both audits have already run this session.')
      end
    elsif p =~ /\A(finish|done|wrap up)/i
      run.step('Finish', 'in_progress')
      run.launch('finisher')
      run.say('Finishing: the finisher will write the report, open YNAB, and clear the board.')
    else
      run.tool('card_list', {}, run.cards.map { |c| {id: c.id, state: c.state, title: c.title} }, delay: 0.3)
      counts = run.cards.group_by(&:state).transform_values(&:size)
      run.say("Board right now: #{counts.empty? ? 'empty' : counts.map { |st, n| "#{n} #{st}" }.join(', ')}. Use a card's buttons or reply box to decide items; I only launch agents.")
    end

  when 'gatherer-filesystem'
    inbox = run.root.previews_dir
    FileUtils.mkdir_p(inbox)
    run.bash('ls -la "$HOME/Documents/Inbox"', "total 128\n-rw-r--r--  1 nate  staff   33256 Sep 18 08:27 Screenshot 2026-09-18 at 8.27.35.png\n-rw-r--r--  1 nate  staff  238515 Sep 18 08:33 Handout Layout Proof.pdf\n", delay: 1.0)
    run.bash('sips -Z 600 "$HOME/Documents/Inbox/Screenshot 2026-09-18 at 8.27.35.png" --out "$GTD_BOARD_ROOT/previews/screenshot.png"', '/Users/nate/Documents/Inbox/Screenshot 2026-09-18 at 8.27.35.png', delay: 0.8)
    run.card_create(title: 'Screenshot 2026-09-18 at 8.27.35.png',
                    sources: [{kind: 'filesystem', key: 'file:/Users/nate/Documents/Inbox/Screenshot 2026-09-18 at 8.27.35.png', display: 'Screenshot 2026-09-18 at 8.27.35.png',
                               attachments: [DemoData.png(File.join(inbox, 'screenshot.png'), seed: 1)]}],
                    capture: {text: 'PNG screenshot, 33 KB, taken Sep 18 08:27. Shows a table of Care and Tonic database-load targets.'})
    run.bash('pdftoppm -png -r 50 -f 1 -l 1 "$HOME/Documents/Inbox/Handout Layout Proof.pdf" "$GTD_BOARD_ROOT/previews/handout"', '', delay: 1.2)
    run.card_create(title: 'Handout Layout Proof.pdf',
                    sources: [{kind: 'filesystem', key: 'file:/Users/nate/Documents/Inbox/Handout Layout Proof.pdf', display: 'Handout Layout Proof.pdf',
                               attachments: [DemoData.png(File.join(inbox, 'handout-1.png'), seed: 4)]}],
                    capture: {text: 'Two-page PDF layout proof titled "A Small Guide to Seeing Clearly". Created Sep 17. No sender or note attached.'})
    run.say('Filesystem inbox captured: 2 cards.')

  when 'gatherer-email'
    run.bash('gtd-email list', "| ID | SUBJECT | FROM |\n" + DemoData::EMAILS.select { |e| e[:folder] == 'INBOX' }.map { |e| "| #{e[:id]} | #{e[:subject]} | #{e[:from]} |" }.join("\n"), delay: 1.4)
    run.bash('gtd-email list --folder "+SaneLater"', "| ID | SUBJECT | FROM |\n" + (DemoData::EMAILS + DemoData::ALERTS).select { |e| e[:folder] == '+SaneLater' }.map { |e| "| #{e[:id]} | #{e[:subject]} | #{e[:from]} |" }.join("\n"), delay: 1.1)
    run.bash('gtd-email list --folder "+SaneNews"', '| ID | SUBJECT | FROM |', delay: 0.7)
    DemoData::EMAILS.each do |email|
      run.bash("gtd-email read #{email[:id]} --folder \"#{email[:folder]}\" --brief", "From: #{email[:from]}\nSubject: #{email[:subject]}\n#{email[:body]}", delay: 0.5)
      run.card_create(title: email[:subject],
                      sources: [{kind: 'email', key: "email:#{email[:folder]}:#{email[:id]}", display: "#{email[:from]} — #{email[:subject]}"}],
                      capture: {text: "From: #{email[:from]}\nFolder: #{email[:folder]}\n\n#{email[:body]}"})
    end
    run.card_create(title: 'Better Stack: Sheep error spike (started and resolved)',
                    sources: DemoData::ALERTS.map { |e| {kind: 'email', key: "email:#{e[:folder]}:#{e[:id]}", display: "#{e[:from]} — #{e[:subject]}",
                                                        links: [{label: 'Incident', url: 'https://uptime.betterstack.com/mobile/incidents/1017006656'}]} },
                    capture: {text: 'Same rubberstamp-production incident: one error, automatically resolved after one minute.'})
    run.say('Email captured: 6 cards from 7 messages.')

  when 'gatherer-todoist'
    run.bash('gtd-action projects > "$GTD_BOARD_ROOT/snapshot/projects.txt"', '', delay: 0.9)
    File.write(File.join(run.root.snapshot_dir, 'projects.txt'), DemoData::PROJECTS)
    run.bash('gtd-action labels > "$GTD_BOARD_ROOT/snapshot/labels.txt"', '', delay: 0.6)
    File.write(File.join(run.root.snapshot_dir, 'labels.txt'), DemoData::LABELS)
    run.bash('gtd-action inbox', DemoData::TODOIST.map { |t| "#{t[:id]} [P4] #{t[:content]}\n  Project: 6CrfvJ92rHF335Fc \"Inbox\"; Parent: none" }.join("\n"), delay: 1.3)
    DemoData::TODOIST.each do |task|
      links = [{label: 'Todoist', url: "https://todoist.com/showTask?id=#{task[:id]}"}]
      links << {label: 'Whisper memo', url: task[:memo]} if task[:memo]
      run.card_create(title: task[:content],
                      sources: [{kind: 'todoist', key: "todoist:#{task[:id]}", display: task[:content], links: links}],
                      capture: {text: task[:transcription] ? 'Whisper capture; transcription attached.' : 'Captured in Todoist inbox with no description.', transcription: task[:transcription]})
    end
    run.say('Todoist inbox captured: 3 cards. Snapshot written.')

  when 'gatherer-tickler'
    run.bash('gtd-reminders due', "5D539281-EF85-400D-A78E-AFD687B34889\tReminders\t0\tnone\t2026-09-22T20:30:00.000Z\tI have to take the garbage out", delay: 0.9)
    run.bash('gtd-reminders overdue', '', delay: 0.5)
    run.card_create(title: 'I have to take the garbage out',
                    sources: [{kind: 'tickler', key: 'reminder:5D539281-EF85-400D-A78E-AFD687B34889', display: 'I have to take the garbage out (due Sep 23 05:30)'}],
                    capture: {text: 'Reminders list: Reminders. Due 2026-09-23 05:30 JST. No notes.'})
    run.say('Tickler captured: 1 card.')

  when 'shepherd'
    proposals = {
      'email:INBOX:121764' => {summary: 'Unsolicited message from an unknown sender with a nonsense name and no content. Obvious spam.', buttons: [['Blackhole', 'Move to +SaneBlackHole so this sender never surfaces again'], ['Archive', 'Archive the email'], ['Trash', 'Delete the email']]},
      'email:INBOX:121731' => {summary: 'Momentum Club weekly summary: confirms 2.5 hours of Japanese study and the intent to repeat. Informational, no new commitment.', buttons: [['Archive', 'Archive the email'], ['Next action', 'Create a next action from this summary'], ['Blackhole', 'Blackhole the sender']]},
      'email:INBOX:121331' => {summary: 'Toyota confirms the inspection for Wednesday, September 30 at 15:00; arrive ten minutes early. No event exists on the primary calendar in that window.', buttons: [['Calendar', 'Add "Toyota inspection/maintenance appointment" to Calendar, Sep 30 14:50 to 15:30 JST, then archive the email'], ['Archive', 'Archive without a calendar entry'], ['Already done', 'Archive; the appointment is already on the calendar']]},
      'email:+SaneLater:11282' => {summary: "Dead Man's Snitch receipt for $19. Financial record, no action.", buttons: [['Archive', 'Archive the receipt'], ['Reference', 'File the receipt under Reference']]},
      'email:+SaneLater:11224' => {summary: 'Jotform will delete inactive-account form data unless you sign in before October 17, 2026. Accepting the next action means you want to keep that data.', buttons: [['Next action', 'Create "Sign in to Jotform to preserve the account\'s form data" in Other Life Actions, computer, P3, deadline 2026-10-17; archive the email'], ['Archive', 'Let the data expire; archive'], ['Blackhole', 'Blackhole Jotform']]},
      'email:+SaneLater:11226' => {summary: 'One Better Stack incident on rubberstamp-production: one error, auto-resolved in a minute. Both messages are the same event.', buttons: [['Archive both', 'Archive both alert emails'], ['Next action', 'Create an action to investigate the error spike']]},
      'file:/Users/nate/Documents/Inbox/Screenshot 2026-09-18 at 8.27.35.png' => {summary: 'Screenshot comparing Care and Tonic database-load targets. It reads like a working note rather than reference; the underlying data lives in the client dashboards.', buttons: [['Trash', 'Move the screenshot to Trash'], ['Reference', 'File under Reference/Speedshop'], ['Next action', 'Create an action from this comparison']]},
      'file:/Users/nate/Documents/Inbox/Handout Layout Proof.pdf' => {summary: 'A two-page layout proof titled "A Small Guide to Seeing Clearly". I cannot tell whether you need to approve it, keep it, or drop it.', buttons: [['Reference', 'File under Reference/Archive/2026'], ['Next action', 'Create "Review the handout proof and send corrections"'], ['Trash', 'Move to Trash']], awaiting_answer: true},
      'todoist:6hWmRX7MC53Q6jfc' => {summary: 'Whisper memo: "I owe the money bag 20,000." Who or what is the money bag, and is this ¥20,000?', buttons: [['It is cash to return', 'Treat this as returning ¥20,000 cash'], ['It is a payment to someone', 'Treat this as paying a person ¥20,000'], ['Trash', 'Delete the capture']], awaiting_answer: true},
      'todoist:6hWhvfQFJJW6HPVc' => {summary: '"Adopt Pstack piece by piece" is a topic, not an action. What is Pstack, and what would adopting it look like?', buttons: [['Someday/maybe', 'Park it as a Someday/Maybe note'], ['Trash', 'Delete the capture']], awaiting_answer: true},
      'todoist:6hWpPXRX57FF75j6' => {summary: '"SearlsSuite" duplicates the verified action "Download and try SearlsSuite" (6hWvr3rJrjQ3Gphq) in Other Life Actions. Neither has a separate-commitments decision.', buttons: [['Delete duplicate', 'Delete this capture and keep 6hWvr3rJrjQ3Gphq'], ['Separate commitments', 'Keep both and record a review decision on each'], ['Complete', 'Complete this capture as already handled']]},
      'reminder:5D539281-EF85-400D-A78E-AFD687B34889' => {summary: 'Tickler surfaced "I have to take the garbage out". Collection is this morning, so delay has a cost. Two-minute candidate, but decision-only here.', buttons: [['Next action', 'Create "Take out the garbage" in Other Life Actions, home + quick, P2; complete the reminder'], ['Complete', 'Complete the reminder; it is already done'], ['Tickler', 'Push the reminder to tomorrow']]}
    }
    freeform = {summary: "Captured from you directly: \"#{run.card&.title}\". This reads as a single next action.", buttons: [['Next action', 'Create it in Other Life Actions, P3'], ['Someday/maybe', 'Park as a Someday/Maybe note'], ['Trash', 'Drop it']]}
    plan = proposals[key] || freeform

    if run.nudge?
      run.say('Handing the card back now.')
      run.card_update(summary: plan[:summary], buttons: plan[:buttons].map { |l, p| {label: l, prompt: p} }, awaiting_answer: plan[:awaiting_answer] == true, state: 'needs_me')
    elsif run.chose
      choice = run.chose
      run.bash('cat USER_CONTEXT.md | head -20', '# User Context ...', delay: 0.4)
      outcomes = run.card.sources.map do |source|
        case source['kind']
        when 'email'
          folder = source['key'].split(':')[1]
          id = source['key'].split(':')[2]
          verb = choice =~ /blackhole/i ? 'blackhole' : choice =~ /trash/i ? 'delete' : 'archive'
          if choice =~ /calendar/i
            run.bash('tools/gtd-calendar new -a "Calendar" "Wed Sep 30 14:50:00 2026" 40m "Toyota inspection/maintenance appointment"', '', delay: 2.5)
            run.bash('tools/gtd-calendar events --calendar "Calendar" --from 2026-09-30 --to 2026-10-01', '[{"summary": "Sep 30 14:50:00 2026 40m Toyota inspection/maintenance appointment", "start": "2026-09-30"}]', delay: 1.5)
            run.say('The wrapper created an all-day event with the time in its title. Undoing my own event and retrying with the locale format.')
            run.bash('tools/gtd-calendar delete --calendar "Calendar" --href "4AKI5N.ics" --expect-etag "1790139242850842368"', '{"deleted": true}', delay: 1.6)
            run.bash('tools/gtd-calendar new -a "Calendar" 09/30/2026 14:50 15:30 "Toyota inspection/maintenance appointment"', '', delay: 2.0)
            run.bash('tools/gtd-calendar events --calendar "Calendar" --from 2026-09-30 --to 2026-10-01', '[{"summary": "Toyota inspection/maintenance appointment", "start": "2026-09-30T14:50:00+09:00", "end": "2026-09-30T15:30:00+09:00"}]', delay: 1.2)
          end
          if choice =~ /next action/i
            run.bash('tools/gtd-action add "Sign in to Jotform to preserve the account\'s form data" --project "Other Life Actions" --labels computer --priority normal --deadline 2026-10-17', "6hc7pGc352fppmvq Sign in to Jotform to preserve the account's form data\nhttps://todoist.com/showTask?id=6hc7pGc352fppmvq", delay: 1.4)
            run.bash('tools/gtd-action show --id 6hc7pGc352fppmvq', "ID: 6hc7pGc352fppmvq\nPriority: P3\nDeadline: 2026-10-17\nLabels: computer", delay: 0.8)
          end
          run.bash("tools/gtd-email #{verb} #{id} --folder \"#{folder}\"", "Message(s) successfully moved from #{folder} to #{verb == 'blackhole' ? '+SaneBlackHole' : 'Archive'}!", delay: 0.9)
          run.bash("tools/gtd-email list --folder \"#{folder}\"", '| ID | SUBJECT |', delay: 0.6)
          {key: source['key'], result: verb == 'blackhole' ? 'blackholed' : verb == 'delete' ? 'deleted' : 'archived', detail: choice =~ /calendar/i ? 'Calendar event Sep 30 14:50–15:30 verified (one malformed event undone)' : choice =~ /next action/i ? 'Task 6hc7pGc352fppmvq created and verified' : ''}
        when 'filesystem'
          if choice =~ /trash/i
            run.bash("trash \"#{source['key'].delete_prefix('file:')}\"", '', delay: 1.0)
            {key: source['key'], result: 'trashed', detail: ''}
          else
            run.bash("mv \"#{source['key'].delete_prefix('file:')}\" \"$HOME/Documents/Reference/Archive/2026/\"", '', delay: 1.0)
            {key: source['key'], result: 'filed', detail: '~/Documents/Reference/Archive/2026/'}
          end
        when 'todoist'
          id = source['key'].split(':')[1]
          if choice =~ /delete|trash/i
            run.bash("tools/gtd-action delete --id #{id}", "https://todoist.com/showTask?id=#{id}", delay: 1.0)
            {key: source['key'], result: 'deleted', detail: 'kept 6hWvr3rJrjQ3Gphq'}
          elsif choice =~ /someday/i
            run.bash('osascript .agents/skills/process-inbox/scripts/create-note.applescript "Adopt Pstack" "#somedaymaybe"', 'Adopt Pstack', delay: 1.1)
            run.bash("tools/gtd-action complete --id #{id}", "https://todoist.com/showTask?id=#{id}", delay: 0.8)
            {key: source['key'], result: 'someday/maybe', detail: 'Apple Note "Adopt Pstack" created; capture completed'}
          else
            run.bash("tools/gtd-action modify --id #{id} --text \"Withdraw ¥20,000 from the ATM and put it back in the money bag\" --project \"Other Life Actions\" --labels errand --priority normal", "https://todoist.com/showTask?id=#{id}", delay: 1.2)
            run.bash("tools/gtd-action show --id #{id}", "ID: #{id}\nContent: Withdraw ¥20,000 from the ATM and put it back in the money bag\nProject: 6CrfvJ92vwPQc7Mq\nPriority: P3\nLabels: errand", delay: 0.7)
            {key: source['key'], result: 'clarified in place', detail: 'Other Life Actions, errand, P3'}
          end
        when 'tickler'
          id = source['key'].split(':')[1]
          if choice =~ /next action/i
            run.bash('tools/gtd-action add "Take out the garbage" --project "Other Life Actions" --labels home,quick --priority high', "6hc7pGqFJFPJXGxq Take out the garbage\nhttps://todoist.com/showTask?id=6hc7pGqFJFPJXGxq", delay: 1.0)
          end
          run.bash("tools/gtd-reminders complete #{id}", "[1] [x] I have to take the garbage out [Reminders]", delay: 0.8)
          {key: source['key'], result: 'completed', detail: choice =~ /next action/i ? 'Task 6hc7pGqFJFPJXGxq created (P2, home, quick)' : ''}
        else
          run.bash("tools/gtd-action add \"#{run.card.title}\" --project \"Other Life Actions\" --priority normal", "6hc7pXXX #{run.card.title}", delay: 1.0)
          {key: source['key'], result: choice =~ /trash/i ? 'dropped' : 'next action created', detail: ''}
        end
      end
      run.card_update(outcomes: outcomes, state: 'done')
    elsif run.message
      text = run.message
      revised = case key
                when 'todoist:6hWmRX7MC53Q6jfc'
                  {summary: "Understood: \"#{text}\". Proposed: rename in place to \"Withdraw ¥20,000 from the ATM and put it back in the money bag\", Other Life Actions, errand, P3, memo link preserved.", buttons: [['Accept', 'Modify the task in place as described'], ['Trash', 'Delete the capture']]}
                when 'todoist:6hWhvfQFJJW6HPVc'
                  {summary: "Understood: \"#{text}\". Proposed: rename to \"Review Pstack's components and note which pieces to adopt\", Other Life Actions, computer + high_energy, P3, link preserved.", buttons: [['Accept', 'Modify the task in place as described'], ['Someday/maybe', 'Park it instead']]}
                when 'file:/Users/nate/Documents/Inbox/Handout Layout Proof.pdf'
                  {summary: "Understood: \"#{text}\". Proposed: archive under Reference/Archive/2026.", buttons: [['Reference', 'File under Reference/Archive/2026'], ['Trash', 'Move to Trash']]}
                else
                  {summary: "Noted: \"#{text}\". Revised proposal: #{plan[:summary]}", buttons: plan[:buttons]}
                end
      run.bash('tools/gtd-action projects | head -5', DemoData::PROJECTS.lines.first(5).join, delay: 0.7)
      run.card_update(summary: revised[:summary], buttons: revised[:buttons].map { |l, p| {label: l, prompt: p} }, awaiting_answer: false, state: 'needs_me')
    else
      # Proposal. One card demonstrates the nudge: it ends its turn without handing back.
      run.bash('cat USER_CONTEXT.md', '# User Context ...', delay: 0.5)
      case run.card.sources.first['kind']
      when 'email' then run.bash("tools/gtd-email read #{key.split(':')[2]} --folder \"#{key.split(':')[1]}\" --brief", 'From: ... (already captured)', delay: 0.9)
      when 'todoist' then run.bash("tools/gtd-action task-comments --id #{key.split(':')[1]}", '(no comments)', delay: 0.9)
      when 'filesystem' then run.tool('read', {'path' => key.delete_prefix('file:')}, 'Read image file [image/png]', delay: 0.9)
      end
      if key == 'email:INBOX:121331'
        run.bash('tools/gtd-calendar events --calendar "Calendar" --from 2026-09-30 --to 2026-10-01', '[]', delay: 1.4)
      end
      if key == 'email:+SaneLater:11224'
        run.say('I have read the email and will propose a deadline-backed action.')
      else
        run.card_update(summary: plan[:summary], buttons: plan[:buttons].map { |l, p| {label: l, prompt: p} }, awaiting_answer: plan[:awaiting_answer] == true, state: 'needs_me')
      end
    end

  when 'audit-dedup'
    if run.chose
      id = run.card_id
      run.bash('tools/gtd-action modify --id 6hCP52r97Hw4fQV7 --text "Draft an outline of what the agent-model evaluation suite for Speedshop and my own work would measure and include" --labels ai,computer,thinking', 'https://todoist.com/showTask?id=6hCP52r97Hw4fQV7', delay: 1.2)
      run.bash('tools/gtd-action delete --id 6hVVGFwfG5R7fRP6', 'https://todoist.com/showTask?id=6hVVGFwfG5R7fRP6', delay: 0.9)
      run.card_update({outcomes: [{key: 'dedup:6hCP52r97Hw4fQV7', result: 'kept and broadened'}, {key: 'dedup:6hVVGFwfG5R7fRP6', result: 'deleted'}], state: 'done'}, id: id)
    else
      run.bash('tools/gtd-action list', "6hCP52r97Hw4fQV7 [P3] Draft outline of what the Speedshop eval suite would measure and include\n6hVVGFwfG5R7fRP6 [P3] Research and propose an agent-model evaluation suite for my own work\n... 70 tasks", delay: 2.0)
      run.bash('tools/gtd-action task-comments --id 6hCP52r97Hw4fQV7', '(no comments)', delay: 0.8)
      run.bash('tools/gtd-action task-comments --id 6hVVGFwfG5R7fRP6', '(no comments)', delay: 0.8)
      run.card_create(title: 'Evaluation suite: two tasks, one outcome',
                      sources: [{kind: 'audit', key: 'dedup:6hCP52r97Hw4fQV7', display: 'Draft outline of what the Speedshop eval suite would measure and include', links: [{label: 'Todoist', url: 'https://todoist.com/showTask?id=6hCP52r97Hw4fQV7'}]},
                                {kind: 'audit', key: 'dedup:6hVVGFwfG5R7fRP6', display: 'Research and propose an agent-model evaluation suite for my own work', links: [{label: 'Todoist', url: 'https://todoist.com/showTask?id=6hVVGFwfG5R7fRP6'}]}],
                      summary: 'Both tasks describe one evaluation suite. Keep 6hCP52r97Hw4fQV7 and broaden it to cover Speedshop and your own work with labels ai, computer, thinking; delete 6hVVGFwfG5R7fRP6, which has no unique comments or descendants.',
                      buttons: [{label: 'Merge as proposed', prompt: 'Broaden the survivor, then delete the duplicate'}, {label: 'Separate commitments', prompt: 'Keep both and record matching review decisions'}],
                      state: 'needs_me')
      run.say('Deduplication audit: 70 tasks checked, 1 unresolved group.')
    end

  when 'audit-priority'
    if run.chose
      id = run.card_id
      run.bash('tools/gtd-action modify --id 6hCP53R8mwC38xhW --priority high', 'https://todoist.com/showTask?id=6hCP53R8mwC38xhW', delay: 1.0)
      run.bash('tools/gtd-action show --id 6hCP53R8mwC38xhW', "ID: 6hCP53R8mwC38xhW\nPriority: P2", delay: 0.6)
      run.card_update({outcomes: [{key: 'priority:6hCP53R8mwC38xhW', result: run.chose =~ /keep/i ? 'kept P3' : 'set to P2'}], state: 'done'}, id: id)
    else
      run.bash("tools/gtd-action list --filter 'p2 & !@priority_audit_snoozed'", '6h76jXFH99xwHfqH [P2] Review Jaci’s app ...', delay: 1.2)
      run.bash("tools/gtd-action list --filter 'p3 & !@priority_audit_snoozed'", '6hCP53R8mwC38xhW [P3] Review and merge Yuki\'s Puma PR ... 63 tasks', delay: 1.4)
      run.bash("tools/gtd-action list --filter '!@deadline_audit_snoozed'", '... 80 tasks', delay: 1.0)
      run.card_create(title: "Review and merge Yuki's Puma PR",
                      sources: [{kind: 'audit', key: 'priority:6hCP53R8mwC38xhW', display: "Review and merge Yuki's Puma PR (P3)", links: [{label: 'Todoist', url: 'https://todoist.com/showTask?id=6hCP53R8mwC38xhW'}]}],
                      summary: 'Currently P3. Yuki is waiting on this review, which is the P2 rule (someone is waiting on me). Propose P3 → P2.',
                      buttons: [{label: 'Set P2', prompt: 'Change priority to P2'}, {label: 'Keep as is', prompt: 'Leave P3'}, {label: 'Snooze from this audit', prompt: 'Add priority_audit_snoozed'}],
                      state: 'needs_me')
      run.say('Priority audit: 77 checked, 1 proposal. Deadline audit: 80 checked, no corrections.')
    end

  when 'finisher'
    done = run.cards.select { |c| c.state == 'done' }
    run.tool('card_list', {'state' => 'done'}, done.map { |c| {id: c.id, title: c.title} }, delay: 0.5)
    report = ["# Inbox #{Date.today}", '', "Processed #{done.size} cards.", ''] + done.map { |c| "- #{c.title}: #{c.outcomes.map { |o| o['result'] }.join(', ')}" }
    logs = File.join(run.root.path, 'logs')
    FileUtils.mkdir_p(logs)
    File.write(File.join(logs, "inbox-#{Date.today}.md"), report.join("\n") + "\n")
    run.tool('write', {'path' => "logs/inbox-#{Date.today}.md"}, "Wrote #{report.size} lines", delay: 0.8)
    run.bash('open "https://app.ynab.com/08734e5a-d7e9-4e6f-bf3e-45d209d1213f/budget"', '', delay: 0.5)
    run.say("Completion report written. #{done.size} cards processed. Opening YNAB and wiping the board.")
    run.wipe
  end
end
