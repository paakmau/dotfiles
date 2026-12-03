$env.config.show_banner = false
$env.config.buffer_editor = 'hx'
$env.config.completions.algorithm = 'fuzzy'

$env.config.history = {
  file_format: sqlite
  isolation: true
  sync_on_enter: true
}

alias o = start
alias g = git
