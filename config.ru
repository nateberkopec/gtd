$LOAD_PATH.unshift File.expand_path('lib', __dir__)
require 'gtd/board/web'

run GTD::Board::Web
