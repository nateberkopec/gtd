workers Integer(ENV.fetch('GTD_BOARD_WORKERS', 4))
threads 5, 5
bind "tcp://127.0.0.1:#{ENV.fetch('GTD_BOARD_PORT', 4680)}"
environment 'production'
preload_app!
pidfile ENV['GTD_BOARD_PUMA_PID'] if ENV['GTD_BOARD_PUMA_PID']
