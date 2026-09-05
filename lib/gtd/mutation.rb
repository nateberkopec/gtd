require 'fileutils'
require 'json'
require 'time'
module GTD
  module Mutation
    def self.record(tool:, action:, resource_type:, resource_id: nil, print: false)
      receipt = {timestamp: Time.now.utc.iso8601, tool: tool, action: action, status: 'success',
                 resource_type: resource_type, resource_id: resource_id}
      path = File.expand_path(ENV.fetch('GTD_AUDIT_LOG', '~/.local/state/gtd/audit.jsonl'))
      begin
        FileUtils.mkdir_p(File.dirname(path), mode: 0o700)
        File.open(path, File::WRONLY | File::APPEND | File::CREAT, 0o600) do |file|
          file.flock(File::LOCK_EX)
          file.puts(JSON.generate(receipt))
        end
        File.chmod(0o600, path)
      rescue SystemCallError => e
        warn "warning: completed mutation but could not write audit log: #{e.message}"
      end
      puts JSON.generate(receipt) if print
      receipt
    end
  end
end
