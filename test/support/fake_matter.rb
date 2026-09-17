# Loaded by an isolated executable in Matter wrapper integration tests.
# State and invocation log are temporary fixture files, never the real library.
require 'json'

File.open(ENV.fetch('FAKE_MATTER_CALLS'), 'a') { |file| file.puts(JSON.generate(ARGV)) }
if ENV['FAKE_MATTER_FAIL']
  warn 'fake Matter: token expired'
  exit 1
end
raise 'Expected items command' unless ARGV.shift == 'items'
command = ARGV.shift
state_path = ENV.fetch('FAKE_MATTER_STATE')
items = JSON.parse(File.read(state_path))
id = ARGV.shift unless %w[list save].include?(command)
options = {}
until ARGV.empty?
  flag = ARGV.shift
  raise "Unexpected argument #{flag}" unless flag.start_with?('--')
  options[flag] = %w[--all --favorite].include?(flag) && command == 'list' ? true : ARGV.shift
end

result = case command
when 'save'
  raise 'Expected queue save' unless options['--status'] == 'queue'
  item = {'id' => 'itm_saved', 'title' => 'Saved fixture', 'url' => options.fetch('--url'), 'status' => 'queue',
          'is_favorite' => false, 'reading_progress' => 0.25, 'processing_status' => 'completed', 'markdown' => "# Article\nFull body"}
  items << item
  ENV['FAKE_MATTER_TRANSIENT_ID'] ? item.merge('id' => ENV['FAKE_MATTER_TRANSIENT_ID']) : item
when 'list'
  status = options.fetch('--status')
  selected = items.select { |item| status == 'all' || item['status'] == status }
  offset = options['--cursor'] ? Integer(options['--cursor']) : 0
  limit = options['--all'] ? selected.size : Integer(options.fetch('--limit', '20'))
  page = selected.drop(offset).first(limit)
  more = offset + page.size < selected.size
  {'results' => page, 'has_more' => more, 'next_cursor' => more ? (offset + page.size).to_s : nil}
when 'get', 'update', 'delete'
  item = items.find { |candidate| candidate['id'] == id }
  unless item
    warn 'fake Matter: item not found'
    exit 1
  end
  case command
  when 'get'
    raise 'Unexpected get options' unless options.empty? || options == {'--include' => 'markdown'}
    options.empty? ? item.reject { |key, _| key == 'markdown' } : item
  when 'update'
    options.each do |key, value|
      case key
      when '--status' then item['status'] = value
      when '--favorite' then item['is_favorite'] = value == 'true'
      when '--progress' then item['reading_progress'] = Float(value)
      else raise "Unexpected update field #{key}"
      end
    end
    item
  when 'delete'
    items.delete(item)
    {'ok' => true, 'message' => "Deleted item #{id}"}
  end
else
  raise "Unexpected Matter command #{command}"
end
File.write(state_path, JSON.generate(items)) if %w[save update delete].include?(command)
puts JSON.generate(result)
