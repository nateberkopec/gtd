require 'sinatra/base'
require 'erb'
require_relative 'store'
require_relative 'transcript'
require_relative 'usage'

module GTD
  module Board
    # Stateless web layer. Reads card files to render, tails the event log for SSE, and writes
    # command files that the daemon consumes. Never touches a Pi process itself.
    class Web < Sinatra::Base
      set :root, __dir__
      set :views, File.join(__dir__, 'views')
      set :public_folder, File.join(__dir__, 'public')
      set :static, true
      set :show_exceptions, false
      set :logging, false

      helpers do
        def store = @store ||= Store.new(Root.default)
        def h(text) = ERB::Util.html_escape(text.to_s)
        def columns = store.cards_by_state
        def pool = store.pool
        def board = store.board

        def chief_running? = store.pool['running'].any? { |row| row['job'] == 'chief' }
        def session_usage = Usage.format(Usage.for_board(store.root))
        def chief_rows = Transcript.for_session_dir(store.chief_session_dir).reject { |row| row[:role] == 'result' }

        SOURCES = [['gatherer-filesystem', 'filesystem', 'Files'], ['gatherer-email', 'email', 'Email'],
                   ['gatherer-todoist', 'todoist', 'Todoist'], ['gatherer-tickler', 'tickler', 'Tickler']].freeze

        def source_status(agent)
          return 'running' if store.pool['running'].any? { |row| row['job'] == agent } || store.pool['queued'].any? { |row| row['job'] == agent }
          (board['gathered'] || []).include?(agent) ? 'done' : 'idle'
        end

        def source_icon(kind)
          {'email' => '✉', 'todoist' => '☑', 'filesystem' => '▤', 'tickler' => '⏰', 'freeform' => '✎', 'audit' => '⚖'}.fetch(kind.to_s, '•')
        end

        def card_partial(card) = erb(:card, layout: false, locals: {card: card})
        def asset_path(name)
          path = File.join(settings.public_folder, name)
          "/#{name}?v=#{File.mtime(path).to_i}"
        end
        def current_card! = store.card(params['id']) || halt(409, JSON.generate({'error' => 'stale board card'}))
        def command!(command, card: nil)
          store.write_command(command, card: card)
          content_type :json
          JSON.generate({'ok' => true})
        end
      end

      get '/' do
        erb :board_page
      end

      get '/board' do
        erb :board, layout: false
      end

      get '/state.json' do
        content_type :json
        JSON.generate({'cards' => store.cards.map(&:to_h), 'pool' => pool, 'board' => board})
      end

      get '/events' do
        content_type 'text/event-stream'
        headers 'Cache-Control' => 'no-cache', 'X-Accel-Buffering' => 'no'
        offset = params['offset'] ? Integer(params['offset']) : store.events_size
        stream do |out|
          out << "retry: 1000\n\n"
          last_beat = Time.now
          loop do
            lines, offset = store.events_since(offset)
            lines.each { |line| out << "data: #{line}\n\n" }
            if Time.now - last_beat > 15
              out << ": keepalive\n\n"
              last_beat = Time.now
            end
            sleep 0.25
          end
        end
      end

      get '/cards/:id/log' do
        card = store.card(params['id']) or halt 404, 'no such card'
        erb :log, layout: false, locals: {card: card, rows: Transcript.for_session_dir(card.session_dir)}
      end

      get '/cards/:id/attachments/:name' do
        card = store.card(params['id']) or halt 404, 'no such card'
        name = File.basename(params['name'])
        path = File.join(card.attachments_dir, name)
        halt 404, 'no such attachment' unless File.file?(path)
        send_file path
      end

      post '/chief/message' do
        command!({'type' => 'chief', 'text' => params['text'].to_s})
      end

      get '/chief' do
        erb :chief, layout: false, locals: {rows: chief_rows}
      end

      post '/cards/:id/act' do
        current_card!
        command!({'type' => 'act', 'button' => params['button'].to_s, 'text' => params['text'].to_s}, card: params['id'])
      end

      post '/cards/:id/message' do
        current_card!
        command!({'type' => 'message', 'text' => params['text'].to_s}, card: params['id'])
      end

      post '/cards/:id/abort' do
        current_card!
        command!({'type' => 'abort'}, card: params['id'])
      end
    end
  end
end
