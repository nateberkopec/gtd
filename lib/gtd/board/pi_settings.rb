require 'json'
require 'fileutils'
require_relative 'root'

module GTD
  module Board
    module PiSettings
      module_function

      def disable_ding(path: File.join(Root.repo, '.pi', 'settings.json'))
        settings = File.exist?(path) ? JSON.parse(File.read(path)) : {}
        ding = settings.fetch('ding', {})
        raise Error, "ding settings must be an object in #{path}" unless ding.is_a?(Hash)
        return if ding['enabled'] == false

        settings['ding'] = ding.merge('enabled' => false)
        FileUtils.mkdir_p(File.dirname(path))
        temporary = "#{path}.#{Process.pid}.tmp"
        File.write(temporary, "#{JSON.pretty_generate(settings)}\n")
        File.rename(temporary, path)
      ensure
        FileUtils.rm_f(temporary) if temporary
      end
    end
  end
end
