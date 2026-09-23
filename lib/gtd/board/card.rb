require_relative 'root'

module GTD
  module Board
    # The card.json contract shared by the Pi extension, the daemon, and the web app.
    # The daemon owns id, owner, history, created_at, updated_at; the agent owns the rest.
    class Card
      STATES = %w[gathered needs_me working done stuck].freeze
      HANDBACK_STATES = %w[needs_me done].freeze
      AGENT_FIELDS = %w[state title summary sources capture buttons awaiting_answer outcomes error].freeze

      attr_reader :root, :data

      def self.load(root, id)
        data = JSONFile.read(File.join(root.card_dir(id), 'card.json'))
        data && new(root, data)
      end

      def self.all(root)
        Dir.glob(File.join(root.cards_dir, '*', 'card.json')).filter_map do |file|
          data = JSONFile.read(file)
          data && new(root, data)
        end.sort_by(&:created_at)
      end

      def self.create(root, attrs, owner:)
        id = Ids.generate
        now = Clock.now
        owner = {'agent' => 'shepherd'}.merge(owner)
        owner['session'] ||= "cards/#{id}"
        data = {
          'id' => id, 'state' => 'gathered', 'title' => '', 'summary' => '', 'sources' => [],
          'capture' => {}, 'buttons' => [], 'awaiting_answer' => false, 'outcomes' => [], 'error' => nil,
          'owner' => owner, 'history' => [{'state' => 'gathered', 'at' => now}],
          'created_at' => now, 'updated_at' => now
        }
        card = new(root, data)
        card.apply(attrs)
        card.save
      end

      def initialize(root, data)
        @root = root
        @data = data
      end

      def id = data['id']
      def state = data['state']
      def title = data['title'].to_s
      def summary = data['summary'].to_s
      def sources = data['sources'] || []
      def buttons = data['buttons'] || []
      def outcomes = data['outcomes'] || []
      def capture = data['capture'] || {}
      def owner = data['owner'] || {}
      def error = data['error']
      def created_at = data['created_at'].to_s
      def awaiting_answer? = data['awaiting_answer'] == true
      def dir = root.card_dir(id)
      def attachments_dir = File.join(dir, 'attachments')
      def session_dir = File.join(root.path, owner.fetch('session', "cards/#{id}"), 'session')
      def source_keys = sources.filter_map { |source| source['key'] }
      def handed_back? = HANDBACK_STATES.include?(state)

      def apply(attrs)
        attrs.each do |key, value|
          key = key.to_s
          next unless AGENT_FIELDS.include?(key)
          raise Error, "invalid state #{value.inspect}" if key == 'state' && !STATES.include?(value)
          transition(value) if key == 'state' && value != state
          data[key] = value
        end
        self
      end

      def transition(new_state)
        data['state'] = new_state
        (data['history'] ||= []) << {'state' => new_state, 'at' => Clock.now}
        self
      end

      def save
        data['updated_at'] = Clock.now
        JSONFile.write(File.join(dir, 'card.json'), data)
        self
      end

      def destroy
        FileUtils.rm_rf(dir)
      end

      def to_h = data
    end
  end
end
