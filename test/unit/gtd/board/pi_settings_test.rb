require 'test_helper'
require 'tmpdir'
require_relative '../../../../lib/gtd/board/pi_settings'

class GTD::Board::PiSettingsTest < Minitest::Test
  def test_disables_ding_without_replacing_other_project_settings
    Dir.mktmpdir do |dir|
      path = File.join(dir, '.pi', 'settings.json')
      FileUtils.mkdir_p(File.dirname(path))
      File.write(path, JSON.generate(
        'defaultModel' => 'gpt-5.6-sol',
        'ding' => {'enabled' => true, 'player' => 'afplay'}
      ))

      GTD::Board::PiSettings.disable_ding(path:)
      GTD::Board::PiSettings.disable_ding(path:)

      settings = JSON.parse(File.read(path))
      assert_equal 'gpt-5.6-sol', settings['defaultModel']
      assert_equal({'enabled' => false, 'player' => 'afplay'}, settings['ding'])
    end
  end
end
